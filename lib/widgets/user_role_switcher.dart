import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class UserRoleSwitcher extends StatelessWidget {
  const UserRoleSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return PopupMenuButton<UserAccount>(
      tooltip: 'Switch Active Actor Account',
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.accent,
              child: Text(
                user.name.substring(0, 1),
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${user.role} • ${user.organization}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
          ],
        ),
      ),
      onSelected: (selectedUser) {
        auth.switchUser(selectedUser);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Switched to ${selectedUser.name} (${selectedUser.role} • ${selectedUser.organization})'),
            duration: const Duration(seconds: 2),
            backgroundColor: AppColors.primary,
          ),
        );
      },
      itemBuilder: (context) {
        return AuthService.demoUsers.map((u) {
          final isSelected = u.id == user.id;
          return PopupMenuItem<UserAccount>(
            value: u,
            child: Row(
              children: [
                Icon(
                  _iconForRole(u.role),
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.name,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${u.role} — ${u.organization}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check, color: AppColors.primary, size: 16),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  IconData _iconForRole(String role) {
    switch (role) {
      case 'Farmer':
        return Icons.agriculture;
      case 'Processor':
        return Icons.precision_manufacturing;
      case 'Distributor':
        return Icons.local_shipping;
      case 'Retailer':
        return Icons.storefront;
      case 'Regulator':
        return Icons.gavel;
      default:
        return Icons.person;
    }
  }
}
