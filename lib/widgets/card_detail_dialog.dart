import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class CardDetailDialog extends StatelessWidget {
  final String nombre;
  final String significado;
  final int orden;
  final String? imageUrl;
  final String? subtitle;

  /// Texto largo de la carta (si el administrador lo cargó).
  final String descripcionExtendida;

  /// Muestra la lectura completa del día (energía, amor, trabajo, consejo…).
  final bool lecturaCompleta;

  /// Acción opcional del botón "Preguntar al Maestro".
  final VoidCallback? onConsultarMaestro;

  const CardDetailDialog({
    super.key,
    required this.nombre,
    required this.significado,
    required this.orden,
    this.imageUrl,
    this.subtitle,
    this.descripcionExtendida = '',
    this.lecturaCompleta = false,
    this.onConsultarMaestro,
  });

  // ── Textos de la lectura del día ────────────────────────────────────────
  // Se eligen según la carta y la fecha, para que cada día cambie la lectura.
  static const List<String> _amor = [
    'Escucha más de lo que hablas: un gesto sincero abre puertas que las palabras no alcanzan.',
    'Es un buen día para sanar un malentendido. La paciencia será tu mejor aliada.',
    'Si estás en pareja, dedica tiempo de calidad sin distracciones. Si no, ábrete a conocer gente nueva.',
    'Pon límites con cariño. Quien te valora sabrá respetar tu espacio.',
    'Un recuerdo del pasado puede volver: tómalo como aprendizaje, no como ancla.',
    'Expresa lo que sientes sin miedo. La honestidad fortalece los lazos verdaderos.',
    'Cuida tu amor propio primero: lo que irradias es lo que atraes.',
  ];
  static const List<String> _trabajo = [
    'Organiza tus pendientes y termina lo que dejaste a medias antes de empezar algo nuevo.',
    'Una conversación clara con alguien de tu entorno laboral puede destrabar una situación.',
    'Revisa tus gastos con calma: el orden en lo pequeño prepara la prosperidad.',
    'Confía en tu criterio, pero analiza los detalles antes de firmar o comprometerte.',
    'Es un día propicio para aprender algo nuevo que impulse tus metas.',
    'La constancia vale más que la prisa. Avanza paso a paso.',
    'Comparte tus ideas: alguien puede ver en ellas una oportunidad.',
  ];
  static const List<String> _consejo = [
    'Regálate unos minutos de silencio al despertar y fija una intención para el día.',
    'Enciende una vela blanca y agradece tres cosas antes de dormir.',
    'Camina al aire libre y deja que tu mente se aclare.',
    'Escribe lo que te preocupa y luego anota un pequeño paso para resolverlo.',
    'Rodéate hoy de personas que sumen y aléjate de lo que te drena.',
    'Ordena un espacio de tu casa: el orden exterior trae calma interior.',
    'Bebe agua, respira profundo y vuelve a tu centro cuando sientas tensión.',
  ];
  static const List<String> _afirmacion = [
    'Estoy abierto a recibir todo lo bueno que el día me trae.',
    'Confío en mi intuición y en mi camino.',
    'Suelto lo que no puedo controlar y me enfoco en lo que sí.',
    'Merezco paz, amor y abundancia.',
    'Cada paso que doy me acerca a la mejor versión de mí.',
    'Mi energía es valiosa y la cuido con amor.',
    'Hoy elijo la calma, la claridad y la gratitud.',
  ];

  String _elegir(List<String> lista, int salto) {
    final now = DateTime.now();
    final dia = now.difference(DateTime(now.year, 1, 1)).inDays;
    return lista[(orden * 3 + dia + salto) % lista.length];
  }

  static void show(
    BuildContext context, {
    required String nombre,
    required String significado,
    required int orden,
    String? imageUrl,
    String? subtitle,
    String descripcionExtendida = '',
    bool lecturaCompleta = false,
    VoidCallback? onConsultarMaestro,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar',
      barrierColor: Colors.black.withOpacity(0.75),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return CardDetailDialog(
          nombre: nombre,
          significado: significado,
          orden: orden,
          imageUrl: imageUrl,
          subtitle: subtitle,
          descripcionExtendida: descripcionExtendida,
          lecturaCompleta: lecturaCompleta,
          onConsultarMaestro: onConsultarMaestro,
        );
      },
      transitionBuilder: (context, anim, secondaryAnim, child) {
        final scaleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
          CurvedAnimation(
            parent: anim,
            curve: Curves.easeOutBack,
          ),
        );
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: anim,
            curve: Curves.easeInOut,
          ),
        );
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(
              scale: scaleAnimation,
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = 180.0;
    final double cardHeight = 330.0;

    return Center(
      child: SingleChildScrollView(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E0000), Color(0xFF111111), Color(0xFF0C0C0C)],
              ),
              border: Border.all(
                color: AppColors.gold.withOpacity(0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.38),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.gold),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  Text(
                    subtitle!.toUpperCase(),
                    style: GoogleFonts.cinzel(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  width: cardWidth,
                  height: cardHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.borderGold.withOpacity(0.6),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.55),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imageUrl != null && imageUrl!.isNotEmpty
                        ? Image.network(
                            imageUrl!,
                            width: cardWidth,
                            height: cardHeight,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Image.asset(
                              'assets/images/tarot/carta_$orden.png',
                              width: cardWidth,
                              height: cardHeight,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            'assets/images/tarot/carta_$orden.png',
                            width: cardWidth,
                            height: cardHeight,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  nombre.toUpperCase(),
                  style: GoogleFonts.cinzel(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Container(
                  width: 60,
                  height: 1.5,
                  color: AppColors.gold.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    significado,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w400,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (descripcionExtendida.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      descripcionExtendida.trim(),
                      style: GoogleFonts.inter(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                if (lecturaCompleta) ...[
                  const SizedBox(height: 22),
                  _seccion(Icons.auto_awesome_rounded, 'Energía del día',
                      'La energía de ${nombre.trim()} te acompaña hoy. ${significado.trim()} Tómala como una guía para observar tu día con otros ojos.'),
                  _seccion(Icons.favorite_rounded, 'En el amor', _elegir(_amor, 0)),
                  _seccion(Icons.work_rounded, 'Trabajo y prosperidad',
                      _elegir(_trabajo, 2)),
                  _seccion(Icons.local_fire_department_rounded,
                      'Consejo ritual', _elegir(_consejo, 4)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.gold.withOpacity(0.08),
                      border:
                          Border.all(color: AppColors.gold.withOpacity(0.35)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'AFIRMACIÓN DEL DÍA',
                          style: GoogleFonts.cinzel(
                            color: AppColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${_elegir(_afirmacion, 1)}"',
                          style: GoogleFonts.inter(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  if (onConsultarMaestro != null) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          onConsultarMaestro!();
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded,
                            color: AppColors.gold, size: 18),
                        label: Text(
                          'Preguntar al Maestro sobre esta carta',
                          style: GoogleFonts.inter(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                              color: AppColors.gold.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    'Lectura simbólica para reflexión y entretenimiento.',
                    style: GoogleFonts.inter(
                      color: Colors.white38,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _seccion(IconData icono, String titulo, String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.18),
              border: Border.all(color: AppColors.gold.withOpacity(0.35)),
            ),
            child: Icon(icono, color: AppColors.gold, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo.toUpperCase(),
                  style: GoogleFonts.cinzel(
                    color: AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  texto,
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
