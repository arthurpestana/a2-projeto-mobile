-- Bolão F1: schema do Supabase. Cole inteiro no SQL Editor ANTES do primeiro login.
-- Regras e decisões: docs/documentacao/ESPECIFICACAO_TECNICA.md § 5 e docs/adr/.

create table perfis (
  id uuid primary key references auth.users on delete cascade,
  nome text not null,
  foto_url text
);

-- espelho do calendário da Jolpica: é aqui que a RLS lê o prazo (ADR-003)
create table corridas (
  temporada int not null,
  rodada int not null,
  nome text not null,
  largada_em timestamptz not null,
  primary key (temporada, rodada)
);

create table grupos (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(trim(nome)) between 3 and 40),
  codigo_convite text not null unique
    default upper(substr(md5(gen_random_uuid()::text), 1, 6)),
  dono_id uuid not null references perfis on delete cascade,
  temporada int not null,
  criado_em timestamptz not null default now()
);

create table membros (
  grupo_id uuid not null references grupos on delete cascade,
  user_id uuid not null references perfis on delete cascade,
  entrou_em timestamptz not null default now(),
  primary key (grupo_id, user_id)
);

create table palpites (
  id uuid primary key default gen_random_uuid(),
  grupo_id uuid not null,
  user_id uuid not null default auth.uid() references perfis on delete cascade,
  temporada int not null,
  rodada int not null,
  p1 text not null,
  p2 text not null,
  p3 text not null,
  criado_em timestamptz not null default now(),
  unique (grupo_id, user_id, temporada, rodada),
  -- palpite só existe enquanto o autor é membro: sair do grupo apaga os palpites (RN-014)
  foreign key (grupo_id, user_id) references membros on delete cascade,
  foreign key (temporada, rodada) references corridas,
  check (p1 <> p2 and p1 <> p3 and p2 <> p3)
);

-- security definer evita recursão: a policy de membros consultaria a própria tabela
create function eh_membro(g uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from membros where grupo_id = g and user_id = auth.uid())
$$;

create function dono_do_grupo(g uuid) returns uuid
language sql stable security definer set search_path = public as $$
  select dono_id from grupos where id = g
$$;

create function corrida_aberta(t int, r int) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from corridas where temporada = t and rodada = r and largada_em > now()
  )
$$;

create function criar_grupo(p_nome text, p_temporada int) returns grupos
language plpgsql security definer set search_path = public as $$
declare g grupos;
begin
  insert into grupos (nome, temporada, dono_id)
  values (trim(p_nome), p_temporada, auth.uid())
  returning * into g;
  insert into membros (grupo_id, user_id) values (g.id, auth.uid());
  return g;
end $$;

-- quem ainda não é membro não enxerga o grupo, então a busca pelo código precisa de security definer
create function entrar_no_grupo(p_codigo text) returns grupos
language plpgsql security definer set search_path = public as $$
declare g grupos;
begin
  select * into g from grupos where codigo_convite = upper(trim(p_codigo));
  if not found then
    raise exception 'Código de convite inválido' using errcode = 'P0002';
  end if;
  insert into membros (grupo_id, user_id) values (g.id, auth.uid())
  on conflict do nothing;
  return g;
end $$;

revoke execute on function criar_grupo, entrar_no_grupo from public, anon;
grant execute on function criar_grupo, entrar_no_grupo to authenticated;

create function criar_perfil() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into perfis (id, nome, foto_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.email),
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end $$;

create trigger ao_criar_usuario after insert on auth.users
for each row execute function criar_perfil();

alter table perfis   enable row level security;
alter table corridas enable row level security;
alter table grupos   enable row level security;
alter table membros  enable row level security;
alter table palpites enable row level security;

create policy perfis_ler   on perfis   for select to authenticated using (true);
-- corridas não tem policy de escrita: só o SQL Editor altera o calendário
create policy corridas_ler on corridas for select to authenticated using (true);

-- grupo nasce só pela função criar_grupo, por isso não há policy de insert
create policy grupos_ler     on grupos for select to authenticated using (eh_membro(id));
create policy grupos_editar  on grupos for update to authenticated
  using (dono_id = auth.uid()) with check (dono_id = auth.uid());
create policy grupos_excluir on grupos for delete to authenticated using (dono_id = auth.uid());

create policy membros_ler  on membros for select to authenticated using (eh_membro(grupo_id));
create policy membros_sair on membros for delete to authenticated
  using (user_id <> dono_do_grupo(grupo_id)
         and auth.uid() in (user_id, dono_do_grupo(grupo_id)));

create policy palpites_ler on palpites for select to authenticated
  using (user_id = auth.uid()
         or (eh_membro(grupo_id) and not corrida_aberta(temporada, rodada)));
create policy palpites_criar on palpites for insert to authenticated
  with check (user_id = auth.uid() and eh_membro(grupo_id)
              and corrida_aberta(temporada, rodada));
create policy palpites_editar on palpites for update to authenticated
  using (user_id = auth.uid() and corrida_aberta(temporada, rodada))
  with check (user_id = auth.uid() and corrida_aberta(temporada, rodada));
create policy palpites_excluir on palpites for delete to authenticated
  using (user_id = auth.uid() and corrida_aberta(temporada, rodada));
