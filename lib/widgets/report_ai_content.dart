import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Botón "Reportar" para respuestas generadas por IA.
///
/// Google Play exige que las apps con contenido generado por IA permitan
/// reportar contenido ofensivo sin salir de la app. Los reportes se guardan
/// en la colección `ai_reports` de Firestore para que el administrador los
/// revise y ajuste las instrucciones de la IA.
class ReportAiContentButton extends StatelessWidget {
  /// Texto generado por la IA que se está reportando.
  final String contenido;

  /// Dónde apareció: 'chat_maestro' o 'tarot'.
  final String origen;

  const ReportAiContentButton({
    super.key,
    required this.contenido,
    required this.origen,
  });

  static const List<String> _motivos = [
    'Ofensivo o irrespetuoso',
    'Contenido sexual o inapropiado',
    'Consejo peligroso o dañino',
    'Información falsa o engañosa',
    'Otro motivo',
  ];

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _abrirDialogo(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.flag_outlined,
                size: 14, color: AppColors.textMuted.withValues(alpha: 0.8)),
            const SizedBox(width: 4),
            Text(
              'Reportar',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: AppColors.textMuted.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirDialogo(BuildContext context) async {
    String? motivo;
    final comentario = TextEditingController();

    final enviar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.bgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          title: Text('Reportar respuesta',
              style: AppTextStyles.titleLarge.copyWith(color: AppColors.gold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Qué problema tiene esta respuesta de la IA?',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                for (final m in _motivos)
                  RadioListTile<String>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.gold,
                    value: m,
                    groupValue: motivo,
                    onChanged: (v) => setLocal(() => motivo = v),
                    title: Text(m,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textPrimary)),
                  ),
                const SizedBox(height: 6),
                TextField(
                  controller: comentario,
                  maxLines: 3,
                  maxLength: 500,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Comentario (opcional)',
                    hintStyle: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.7)),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancelar',
                  style: AppTextStyles.titleMedium
                      .copyWith(color: AppColors.textMuted)),
            ),
            TextButton(
              onPressed: motivo == null ? null : () => Navigator.pop(ctx, true),
              child: Text('Enviar reporte',
                  style: AppTextStyles.titleMedium.copyWith(
                      color: motivo == null
                          ? AppColors.textMuted
                          : AppColors.gold,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );

    if (enviar != true || motivo == null) {
      comentario.dispose();
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('ai_reports').add({
        'uid': user?.uid,
        'origen': origen,
        'motivo': motivo,
        'comentario': comentario.text.trim(),
        'contenido':
            contenido.length > 4000 ? contenido.substring(0, 4000) : contenido,
        'estado': 'pendiente',
        'createdAt': FieldValue.serverTimestamp(),
      });
      messenger?.showSnackBar(const SnackBar(
          content: Text('Gracias. Revisaremos esta respuesta.')));
    } catch (e) {
      messenger?.showSnackBar(const SnackBar(
          content: Text('No se pudo enviar el reporte. Intenta de nuevo.')));
    } finally {
      comentario.dispose();
    }
  }
}
