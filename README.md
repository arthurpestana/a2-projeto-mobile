# Box Box

Bolão de Fórmula 1 entre amigos: cada um aposta o pódio de cada GP até a largada, os palpites só
aparecem para o grupo depois que a corrida começa, e o ranking soma os pontos com o resultado
oficial, sem ninguém digitar nada.

Trabalho final de **Programação para Dispositivos Móveis I** (2026-2), Sistemas de Informação,
Unitins. Professora Madianita Bogo Marioti.

## Integrantes (Grupo 3)

- Arthur Henrique Pestana Schneider
- Bruno Sales Noleto
- Gabriel Vieira
- Victor

## Tema

### Contexto

Bolão de F1 entre amigos costuma rodar no grupo do WhatsApp ou numa planilha, e funciona até dar
briga:

- **Palpite fora do prazo:** alguém manda ou edita o palpite depois da largada, e ninguém consegue
  provar.
- **Palpite copiado:** quem palpita por último vê o palpite de todo mundo e escolhe com vantagem.
- **Conta manual:** alguém precisa conferir o resultado e somar os pontos de cada um a cada corrida.
  Erra, esquece e desiste no meio da temporada.

O Box Box resolve os três: **o prazo e o sigilo são garantidos pelo banco** (RLS do Supabase), não
pela tela, e o resultado vem da API oficial.

### Objetivos

- Permitir que um grupo de amigos dispute um bolão de pódio da F1 durante a temporada.
- Garantir que ninguém palpite depois da largada nem veja o palpite alheio antes dela.
- Calcular pontos e ranking automaticamente a partir do resultado oficial.
- Aplicar os conteúdos da disciplina: Flutter, MVVM, consumo de API REST, Supabase com login Google
  e RLS, formulários com validação e filtros na consulta.

### Escopo

| Área | O que o app faz |
|---|---|
| Acesso | Login com conta Google, sessão mantida entre aberturas, botão de sair |
| Grupos | Criar grupo, entrar por código de convite de 6 caracteres, renomear e excluir (dono), sair, remover membro (dono) |
| Calendário | Corridas da temporada no horário local, com a situação de cada uma (aberta, encerrada, com resultado) |
| Palpite | Escolher 1º, 2º e 3º entre os pilotos do grid; criar, editar e excluir até a largada |
| Palpites da corrida | Depois da largada, os palpites do grupo com os pontos, filtrados por participante e por piloto |
| Ranking | Classificação do grupo na temporada, com pontos e acertos exatos |
| Pilotos | Grid atual com foto, número, equipe e cor |

Fora do escopo: dinheiro ou prêmio, sprint e classificação (só a corrida principal), notificações,
login por e-mail e senha, relatório em PDF, iOS e desktop.

## APIs

| API | Para quê |
|---|---|
| [Jolpica F1](https://api.jolpi.ca/ergast/f1/) (pública, sem chave) | calendário, grid e resultado oficial |
| [OpenF1](https://openf1.org) (pública, sem chave) | foto dos pilotos e cor das equipes |
| [Supabase](https://supabase.com) (API interna) | login Google, banco com RLS e funções |

A sigla de 3 letras do piloto (NOR, VER) liga as duas APIs externas ao banco. Se a OpenF1 cair, o
app continua funcionando, só sem as fotos.

## Como rodar

Pré-requisitos: Flutter ≥ 3.47, Chrome (para a Web) ou um emulador ou celular Android, e um
projeto Supabase configurado conforme o [RUNBOOK](docs/documentacao/RUNBOOK.md) (§ 2 e § 3: rodar
`supabase/schema.sql` e `supabase/seed_corridas_2026.sql`, ativar o login Google).

1. Crie o `env.json` a partir do exemplo e preencha `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`
   (em *Project Settings → API* no Supabase). O arquivo fica fora do Git.

   ```powershell
   copy env.example.json env.json
   ```

2. Instale as dependências e rode:

   ```powershell
   flutter pub get
   flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json   # navegador
   flutter run --dart-define-from-file=env.json                             # Android
   flutter test                                                             # testes
   ```

A porta 3000 é obrigatória na Web: é o endereço de retorno do login Google cadastrado no Supabase.

## Telas

| Login | Início | Corrida |
|---|---|---|
| ![Login](assets/prints/login.png) | ![Início](assets/prints/inicio.png) | ![Corrida](assets/prints/corrida.png) |

| Formulário de palpite | Grupos | Grupo (ranking) |
|---|---|---|
| ![Formulário de palpite](assets/prints/palpite.png) | ![Grupos](assets/prints/grupos.png) | ![Grupo](assets/prints/grupo.png) |

| Palpites do membro | Pilotos |
|---|---|
| ![Palpites do membro](assets/prints/palpites-do-membro.png) | ![Pilotos](assets/prints/pilotos.png) |

## Documentação

| Se você quer... | Leia |
|---|---|
| Entender o problema e o escopo | [docs/documentacao/CONTEXT.md](docs/documentacao/CONTEXT.md) |
| Ver como cada requisito da disciplina é cumprido | [docs/documentacao/REQUISITOS_DA_DISCIPLINA.md](docs/documentacao/REQUISITOS_DA_DISCIPLINA.md) |
| Saber as regras do bolão | [docs/documentacao/REGRAS_DE_NEGOCIO.md](docs/documentacao/REGRAS_DE_NEGOCIO.md) |
| Ver a identidade visual | [docs/documentacao/BRAND_SPEC.md](docs/documentacao/BRAND_SPEC.md) |
| Programar | [docs/documentacao/ESPECIFICACAO_TECNICA.md](docs/documentacao/ESPECIFICACAO_TECNICA.md) |
| Configurar e apresentar | [docs/documentacao/RUNBOOK.md](docs/documentacao/RUNBOOK.md) |
| Entender as decisões | [docs/adr/](docs/adr/) |
| Ver os diagramas | [docs/diagramas/DIAGRAMAS.md](docs/diagramas/DIAGRAMAS.md) |
