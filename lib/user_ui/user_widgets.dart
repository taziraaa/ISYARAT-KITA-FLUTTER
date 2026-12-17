import 'package:material_ui/material_ui.dart';

import 'user_motion.dart';
import 'user_theme.dart';

// ───────────────────────── Scaffold ─────────────────────────

/// Scaffold standar halaman USER. Menerapkan tema USER walaupun halaman
/// dibuka lewat Navigator (yang berada di atas tema aplikasi).
class UserScaffold extends StatelessWidget {
  const UserScaffold({super.key, required this.body, this.bottomNavigationBar});

  final Widget body;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) => Theme(
        data: userTheme,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: bottomNavigationBar == null,
            child: body,
          ),
          bottomNavigationBar: bottomNavigationBar,
        ),
      );
}

/// Badan halaman yang dapat di-scroll dengan lebar maksimum terpusat.
class UserPageBody extends StatelessWidget {
  const UserPageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 28),
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kUserMaxWidth),
          child: ListView(padding: padding, children: children),
        ),
      );
}

// ───────────────────────── Brand ─────────────────────────

class UserLogoMark extends StatelessWidget {
  const UserLogoMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.28),
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.1),
          color: UserColors.tint,
          child: Image.asset(
            'assets/Logo/logo_mark.png',
            fit: BoxFit.contain,
            semanticLabel: 'Logo IsyaratKita',
          ),
        ),
      );
}

class UserLogoLockup extends StatelessWidget {
  const UserLogoLockup({super.key, this.markSize = 40, this.fontSize = 22});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          UserLogoMark(size: markSize),
          const SizedBox(width: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Isyarat',
                  style: UserText.base(
                    size: fontSize,
                    weight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                TextSpan(
                  text: 'Kita',
                  style: UserText.base(
                    size: fontSize,
                    weight: FontWeight.w800,
                    color: UserColors.primary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Avatar berisi inisial nama pengguna.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: UserColors.tint,
        border: Border.all(color: UserColors.border),
      ),
      child: Text(
        initial,
        style: UserText.base(
          size: size * 0.42,
          weight: FontWeight.w800,
          color: UserColors.primary,
        ),
      ),
    );
  }
}

// ───────────────────────── Headers ─────────────────────────

/// Tombol kembali + judul untuk halaman yang dibuka dari halaman lain.
class UserBackHeader extends StatelessWidget {
  const UserBackHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kUserMaxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Kembali',
                  child: Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(UserRadius.button),
                      side: const BorderSide(color: UserColors.border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(UserRadius.button),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 22,
                          color: UserColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: UserText.heading(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Banner teal besar sebagai kepala halaman. Isinya bebas (teks putih).
class UserHeroCard extends StatelessWidget {
  const UserHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 26, 24, 26),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: double.infinity,
          color: UserColors.primary,
          child: Stack(
            children: [
              Positioned(
                right: -36,
                top: -44,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                bottom: -54,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      );
}

/// Judul besar untuk halaman tab (Modul, Kamus, Profile), berbentuk banner.
class UserTabTitle extends StatelessWidget {
  const UserTabTitle(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 22),
        child: UserHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: UserText.display(color: Colors.white),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 10),
                Text(
                  subtitle!,
                  style: UserText.body(
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class UserSectionHeader extends StatelessWidget {
  const UserSectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.trailingText,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailingText;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Text(title, style: UserText.heading())),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: Text(actionLabel!, style: UserText.link(size: 13)),
            )
          else if (trailingText != null)
            Text(trailingText!, style: UserText.caption()),
        ],
      );
}

// ───────────────────────── Buttons ─────────────────────────

class UserPrimaryButton extends StatelessWidget {
  const UserPrimaryButton(
    this.label, {
    super.key,
    this.icon,
    this.onTap,
    this.loading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final active = onTap != null || loading;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Material(
        color: active
            ? UserColors.primary
            : UserColors.primary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(UserRadius.button),
        child: InkWell(
          borderRadius: BorderRadius.circular(UserRadius.button),
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loading) ...[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: UserText.button(),
                    ),
                  ),
                  if (icon != null && !loading) ...[
                    const SizedBox(width: 8),
                    Icon(icon, size: 20, color: Colors.white),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UserOutlineButton extends StatelessWidget {
  const UserOutlineButton(this.label, {super.key, this.icon, this.onTap});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(UserRadius.button),
            side: BorderSide(
              color: onTap == null
                  ? UserColors.border
                  : UserColors.primary,
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(UserRadius.button),
            onTap: onTap,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: UserColors.primary),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: UserText.button(color: UserColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

// ───────────────────────── Cards & info ─────────────────────────

/// Card putih dengan border halus dan bayangan tipis.
class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = UserRadius.card,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor ?? UserColors.border),
          boxShadow: [
            BoxShadow(
              color: UserColors.ink.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

/// Kotak informasi / petunjuk. [error] memakai warna error fungsional.
class UserNotice extends StatelessWidget {
  const UserNotice({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.error = false,
  });

  final IconData icon;
  final String text;
  final String? title;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final accent = error ? UserColors.error : UserColors.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: error ? UserColors.errorBg : UserColors.tint,
        borderRadius: BorderRadius.circular(UserRadius.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title!, style: UserText.label(color: accent)),
                  const SizedBox(height: 4),
                ],
                Text(
                  text,
                  style: UserText.base(
                    size: 14,
                    height: 1.5,
                    color: error ? UserColors.error : UserColors.ink,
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

class UserBadge extends StatelessWidget {
  const UserBadge(
    this.text, {
    super.key,
    this.icon,
    this.solid = false,
    this.outlined = false,
  });

  final String text;
  final IconData? icon;

  /// Latar teal penuh dengan teks putih.
  final bool solid;

  /// Latar putih dengan border (untuk status netral).
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final fg = solid ? Colors.white : UserColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid
            ? UserColors.primary
            : (outlined ? Colors.white : UserColors.tint),
        borderRadius: BorderRadius.circular(20),
        border: outlined ? Border.all(color: UserColors.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: UserText.base(
                size: 11.5,
                weight: FontWeight.w700,
                color: outlined ? UserColors.body : fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak ikon persegi membulat berlatar teal lembut.
class UserIconBox extends StatelessWidget {
  const UserIconBox({super.key, required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: UserColors.tint,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(icon, size: size * 0.5, color: UserColors.primary),
      );
}

class UserProgressBar extends StatelessWidget {
  const UserProgressBar(this.value, {super.key, this.height = 8});

  /// Nilai 0..1.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: v),
        duration: userDuration(context, const Duration(milliseconds: 600)),
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) => LinearProgressIndicator(
          value: animated,
          minHeight: height,
          backgroundColor: UserColors.tint,
          valueColor: const AlwaysStoppedAnimation(UserColors.primary),
        ),
      ),
    );
  }
}

// ───────────────────────── State views ─────────────────────────

class UserLoading extends StatelessWidget {
  const UserLoading({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
}

/// Tampilan kosong / error yang ramah.
class UserStateMessage extends StatelessWidget {
  const UserStateMessage({
    super.key,
    required this.icon,
    required this.text,
    this.title,
  });

  final IconData icon;
  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserIconBox(icon: icon, size: 56),
              const SizedBox(height: 16),
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: UserText.heading(),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                text,
                textAlign: TextAlign.center,
                style: UserText.body(size: 14),
              ),
            ],
          ),
        ),
      );
}

// ───────────────────────── Form ─────────────────────────

class UserField extends StatelessWidget {
  const UserField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscure = false,
    this.error = false,
    this.suffix,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
  final bool error;
  final Widget? suffix;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(UserRadius.field),
          borderSide: BorderSide(color: color, width: width),
        );
    final idle = error ? UserColors.error : UserColors.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: UserText.label()),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: UserText.base(size: 15),
          cursorColor: UserColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: UserText.base(size: 15, color: UserColors.muted),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(
                    prefixIcon,
                    size: 20,
                    color: error ? UserColors.error : UserColors.body,
                  ),
            suffixIcon: suffix,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: border(idle, 1.2),
            enabledBorder: border(idle, 1.2),
            focusedBorder:
                border(error ? UserColors.error : UserColors.primary, 1.8),
          ),
        ),
      ],
    );
  }
}

/// Kolom hanya-baca (mis. email) dengan ikon kunci.
class UserReadOnlyField extends StatelessWidget {
  const UserReadOnlyField({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: UserText.label()),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: UserColors.tint.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(UserRadius.field),
              border: Border.all(color: UserColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: UserText.base(size: 15, color: UserColors.body),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: UserColors.muted,
                ),
              ],
            ),
          ),
        ],
      );
}

// ───────────────────────── Media ─────────────────────────

class UserSignImage extends StatelessWidget {
  const UserSignImage(
    this.asset, {
    super.key,
    this.radius = 14,
    this.fit = BoxFit.cover,
  });

  final String asset;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(asset, width: double.infinity, fit: fit),
      );
}

// ───────────────────────── Bottom navigation ─────────────────────────

class _NavItem {
  const _NavItem(this.icon, this.activeIcon, this.label);

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class UserBottomNav extends StatelessWidget {
  const UserBottomNav({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = <_NavItem>[
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Beranda'),
    _NavItem(Icons.menu_book_outlined, Icons.menu_book_rounded, 'Modul'),
    _NavItem(Icons.sign_language_outlined, Icons.sign_language_rounded, 'Kamus'),
    _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: UserColors.primary,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: UserColors.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      _NavButton(
                        item: _items[i],
                        selected: i == index,
                        onTap: () => onTap(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = userDuration(context, kUserBase);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          height: 48,
          constraints: const BoxConstraints(minWidth: 48),
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? item.activeIcon : item.icon,
                size: 22,
                color: selected
                    ? UserColors.primary
                    : Colors.white.withValues(alpha: 0.65),
              ),
              AnimatedSize(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment.centerLeft,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: UserText.base(
                            size: 13,
                            weight: FontWeight.w700,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Dialog ─────────────────────────

/// Menampilkan dialog dengan animasi scale + fade.
Future<T?> showUserDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Tutup dialog',
      barrierColor: UserColors.scrim,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) =>
          _UserDialogFrame(child: builder(dialogContext)),
      transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
        if (userReduceMotion(dialogContext)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );

class _UserDialogFrame extends StatelessWidget {
  const _UserDialogFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
        data: userTheme,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(UserRadius.dialog),
                    side: const BorderSide(color: UserColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SingleChildScrollView(child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
