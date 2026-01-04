import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../registrasi/domain/entities/registrasi.dart';

class LaporanRegistrasiItem extends StatelessWidget {
  const LaporanRegistrasiItem({
    super.key,
    required this.registrasi,
    required this.onTap,
  });

  final Registrasi registrasi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusLg,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.borderRadiusLg,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderRadiusLg,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Leading: Status Icon
                _buildStatusIcon(),
                const SizedBox(width: 14),

                // Content: Patient Name & Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        registrasi.pasien?.nama ?? 'Tanpa Nama',
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              registrasi.noReg,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.mutedForeground,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: CircleAvatar(
                              radius: 1.5,
                              backgroundColor: AppColors.mutedForeground
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: AppColors.mutedForeground,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            Formatters.formatDate(registrasi.tglJamReg),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.mutedForeground,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Trailing: Simple Chevron
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedForeground.withValues(alpha: 0.5),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    Color color;
    IconData icon;

    switch (registrasi.status) {
      case RegistrasiStatus.perluPersetujuan:
        color = AppColors.purple;
        icon = Icons.hourglass_empty_rounded;
        break;
      case RegistrasiStatus.belumDibuatTagihan:
        color = AppColors.indigo;
        icon = Icons.receipt_long_rounded;
        break;
      case RegistrasiStatus.belumDiisi:
      default:
        color = AppColors.amber;
        icon = Icons.edit_outlined;
        break;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
