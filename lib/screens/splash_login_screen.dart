import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/catalog_provider.dart';
import '../services/api_service.dart';
import '../widgets/artwork_image.dart';
import '../widgets/cardoso_logo.dart';
import 'artist_picker_screen.dart';
import 'main_shell_screen.dart';

/// Tela inicial (Splash / Login) fiel à Tela 1 do protótipo no Figma "Cardoso Sound".
class SplashLoginScreen extends StatelessWidget {
  const SplashLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          // Colagem inclinada de capas musicais no topo (conforme Figma Screen 1)
          SizedBox(
            height: size.height * 0.48,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                const _TopAlbumCollage(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.withAlpha(45),
                        AppColors.background.withAlpha(180),
                        AppColors.background,
                      ],
                      stops: const <double>[0.0, 0.72, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Conteúdo principal
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: <Widget>[
                  SizedBox(height: size.height * 0.31),
                  const CardosoLogo(size: 88, color: Colors.white),
                  const SizedBox(height: 14),
                  const Text(
                    'Cardoso Sound',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sua trilha sonora em qualquer lugar.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                  const Spacer(),

                  // Botão primário laranja: Cadastre-se (Figma Screen 1 -> leva ao Artist Picker Screen 2)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ArtistPickerScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandOrange,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Cadastre-se',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Botões sociais estilizados conforme o Figma
                  _SocialOutlineButton(
                    label: 'Continue com o Google',
                    leading: const _ProviderBadge(
                      letter: 'G',
                      color: Color(0xFFEA4335),
                    ),
                    onTap: () => _enterDirectly(context, 'Usuário Google'),
                  ),
                  const SizedBox(height: 10),
                  _SocialOutlineButton(
                    label: 'Continue com o Facebook',
                    leading: const _ProviderBadge(
                      letter: 'f',
                      color: Color(0xFF1877F2),
                    ),
                    onTap: () => _enterDirectly(context, 'Usuário Facebook'),
                  ),
                  const SizedBox(height: 10),
                  _SocialOutlineButton(
                    label: 'Continue com o GitHub',
                    leading: const Icon(
                      Icons.code_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onTap: () => _enterDirectly(context, 'Dev Cardoso'),
                  ),

                  const SizedBox(height: 18),

                  // Botão compacto "Entrar" (Figma Screen 1)
                  SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => _showLoginSheet(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.login_rounded, size: 17),
                      label: const Text(
                        'Entrar',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _enterDirectly(BuildContext context, String displayName) {
    context.read<CatalogProvider>().updateUserProfile(name: displayName);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
    );
  }

  void _showLoginSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (_) => _LoginModalContent(
        onQuickEnter: () => _enterDirectly(context, 'Cardoso Listener'),
        onAuthenticated: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
          );
        },
      ),
    );
  }
}

class _LoginModalContent extends StatefulWidget {
  final VoidCallback onQuickEnter;
  final VoidCallback onAuthenticated;

  const _LoginModalContent({
    required this.onQuickEnter,
    required this.onAuthenticated,
  });

  @override
  State<_LoginModalContent> createState() => _LoginModalContentState();
}

class _LoginModalContentState extends State<_LoginModalContent> {
  final TextEditingController _emailCtrl = TextEditingController(
    text: 'aluno@cardososound.app',
  );
  final TextEditingController _passCtrl = TextEditingController(
    text: '12345678',
  );
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final ApiService api = context.read<ApiService>();
    final CatalogProvider catalog = context.read<CatalogProvider>();
    final AuthResult result = await api.signIn(
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;

    if (result.success) {
      catalog.updateUserProfile(
        name: result.userName,
        email: result.userEmail,
      );
      Navigator.pop(context);
      widget.onAuthenticated();
    } else {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Falha ao autenticar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 6, 24, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Entrar no Cardoso Sound',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Conecte com sua conta na cardoso-sound-api ou entre direto no modo demonstração.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Entrar',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onQuickEnter();
              },
              child: const Text(
                'Entrar rápido (Modo Apresentação)',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopAlbumCollage extends StatelessWidget {
  const _TopAlbumCollage();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Opacity(
        opacity: 0.45,
        child: Transform.rotate(
          angle: -math.pi / 14,
          child: Transform.scale(
            scale: 1.25,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const <Widget>[
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-1/200/200',
                      width: 92,
                      height: 92,
                      borderRadius: 12,
                      accentColor: Color(0xFFB8292F),
                    ),
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-2/200/200',
                      width: 92,
                      height: 92,
                      isCircle: true,
                      accentColor: Color(0xFF0D73EC),
                    ),
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-3/200/200',
                      width: 92,
                      height: 92,
                      borderRadius: 12,
                      accentColor: Color(0xFF148A08),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const <Widget>[
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-4/200/200',
                      width: 96,
                      height: 96,
                      isCircle: true,
                      accentColor: Color(0xFFD8611B),
                    ),
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-5/200/200',
                      width: 96,
                      height: 96,
                      borderRadius: 12,
                      accentColor: Color(0xFF8D67AB),
                    ),
                    ArtworkImage(
                      imageUrl: 'https://picsum.photos/seed/collage-6/200/200',
                      width: 96,
                      height: 96,
                      isCircle: true,
                      accentColor: Color(0xFF0E5A68),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialOutlineButton extends StatelessWidget {
  final String label;
  final Widget leading;
  final VoidCallback onTap;

  const _SocialOutlineButton({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderSubtle, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(width: 24, child: Center(child: leading)),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }
}

class _ProviderBadge extends StatelessWidget {
  final String letter;
  final Color color;

  const _ProviderBadge({required this.letter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
