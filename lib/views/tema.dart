import 'package:material_ui/material_ui.dart';

// Valores do docs/documentacao/BRAND_SPEC.md; mude lá primeiro.
abstract final class Cores {
  static const carbono = Color(0xFF15151E);
  static const superficie = Color(0xFF1C1C25);
  static const superficieAlta = Color(0xFF303037);
  static const borda = Color(0xFF47464C);
  static const texto = Color(0xFFFFFFFF);
  static const textoSecundario = Color(0xFFAAAAAA);
  static const textoCampo = Color(0xFFC0C0C8);
  static const vermelho = Color(0xFFE10600);
  static const aberto = Color(0xFF21C45D);
  static const erro = Color(0xFFFF8A80);
  static const ouro = Color(0xFFF5C518);
  static const prata = Color(0xFFC0C0C8);
  static const bronze = Color(0xFFCD7F32);
}

const _fonteTexto = 'TitilliumWeb';
const _fonteTitulo = 'Unbounded';

ThemeData criarTema() {
  const formatoPilula = StadiumBorder();
  const cantoCartao = BorderRadius.all(Radius.circular(8));
  // O textStyle do botão substitui o do tema inteiro, então a família precisa vir junto.
  const estiloTextoBotao = TextStyle(
      fontFamily: _fonteTexto, fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.5);

  final temaBase = ThemeData(
    colorScheme: const ColorScheme.dark(
      primary: Cores.vermelho,
      onPrimary: Cores.texto,
      secondary: Cores.vermelho,
      onSecondary: Cores.texto,
      surface: Cores.carbono,
      onSurface: Cores.texto,
      onSurfaceVariant: Cores.textoSecundario,
      surfaceContainer: Cores.superficie,
      surfaceContainerHigh: Cores.superficieAlta,
      outline: Cores.borda,
      error: Cores.erro,
    ),
    scaffoldBackgroundColor: Cores.carbono,
    fontFamily: _fonteTexto,
  );
  final textoBase = temaBase.textTheme;

  return temaBase.copyWith(
    textTheme: textoBase.copyWith(
      // Unbounded é larga: tamanhos menores que os do site para caber em 360 dp.
      displaySmall: textoBase.displaySmall?.copyWith(
          fontFamily: _fonteTitulo, fontSize: 28, fontWeight: FontWeight.w900),
      headlineSmall: textoBase.headlineSmall?.copyWith(
          fontFamily: _fonteTitulo, fontSize: 20, fontWeight: FontWeight.w900),
      titleLarge: textoBase.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      bodyLarge: textoBase.bodyLarge?.copyWith(fontSize: 16),
      labelLarge: textoBase.labelLarge?.merge(estiloTextoBotao),
      labelSmall: textoBase.labelSmall?.copyWith(
          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Cores.carbono,
      foregroundColor: Cores.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
          fontFamily: _fonteTitulo, fontSize: 18, fontWeight: FontWeight.w900, color: Cores.texto),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: formatoPilula,
        minimumSize: const Size(0, 48),
        textStyle: estiloTextoBotao,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: formatoPilula,
        minimumSize: const Size(0, 48),
        foregroundColor: Cores.texto,
        side: const BorderSide(color: Cores.borda),
        textStyle: estiloTextoBotao,
      ),
    ),
    // O padrão pinta o texto de vermelho, que fica abaixo de 4,5:1 em todos os fundos do app.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Cores.texto, textStyle: estiloTextoBotao),
    ),
    chipTheme: const ChipThemeData(
      shape: formatoPilula,
      backgroundColor: Cores.superficieAlta,
      side: BorderSide.none,
    ),
    cardTheme: const CardThemeData(
      color: Cores.superficie,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: cantoCartao),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Cores.superficieAlta,
      border: const OutlineInputBorder(borderRadius: cantoCartao, borderSide: BorderSide.none),
      hintStyle: const TextStyle(color: Cores.textoCampo),
      labelStyle: const TextStyle(color: Cores.textoCampo),
      // O padrão pinta o rótulo em foco de vermelho, que some sobre o campo (2,6:1).
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((estados) => TextStyle(
            color: estados.contains(WidgetState.error) ? Cores.erro : Cores.texto,
          )),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Cores.superficie,
      indicatorColor: Cores.vermelho,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Cores.vermelho,
      foregroundColor: Cores.texto,
      shape: formatoPilula,
      extendedTextStyle: estiloTextoBotao,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Cores.superficieAlta,
      contentTextStyle: TextStyle(fontFamily: _fonteTexto, fontSize: 15, color: Cores.texto),
    ),
    // Vermelho em texto pequeno sobre o carbono não passa no contraste: a aba ativa é branca.
    tabBarTheme: const TabBarThemeData(
      labelColor: Cores.texto,
      unselectedLabelColor: Cores.textoSecundario,
      indicatorColor: Cores.vermelho,
      labelStyle: estiloTextoBotao,
      unselectedLabelStyle: estiloTextoBotao,
    ),
  );
}
