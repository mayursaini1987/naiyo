import 'package:flutter/material.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Segmented role selector allowing choice between Customer and Salon Owner flows.
class RoleSelectorTile extends StatelessWidget {
  const RoleSelectorTile({
    super.key,
    required this.selectedRole,
    required this.onSelect,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onSelect;

  static const Color _primaryCoral = Color(0xFFE05D56);
  static const Color _primaryTint = Color(0xFFFEF2F1);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF7D7D7D);
  static const Color _borderGrey = Color(0xFFE2E2E2);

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
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelect(role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected ? _primaryTint : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? _primaryCoral : _borderGrey,
                    width: isSelected ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      role == UserRole.customer
                          ? Icons.person_outline_rounded
                          : Icons.storefront_outlined,
                      size: 18,
                      color: isSelected ? _primaryCoral : _textGrey,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        role.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.label,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? _primaryCoral : _textDark,
                        ),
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
