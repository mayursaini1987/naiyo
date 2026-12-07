import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Toggle chip allowing selection between Customer and Salon Owner flows.
class RoleSelectorTile extends StatelessWidget {
  const RoleSelectorTile({
    super.key,
    required this.selectedRole,
    required this.onSelect,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: UserRole.values.map((role) {
        final isSelected = role == selectedRole;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: role == UserRole.customer ? 6 : 0,
              left: role == UserRole.salonOwner ? 6 : 0,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onSelect(role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? AppColorConstants.primary : AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColorConstants.primary : AppColorConstants.border,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      role == UserRole.customer
                          ? Icons.person_outline_rounded
                          : Icons.storefront_outlined,
                      color: isSelected ? AppColorConstants.accent : AppColorConstants.textSecondary,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      role.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColorConstants.white : AppColorConstants.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
