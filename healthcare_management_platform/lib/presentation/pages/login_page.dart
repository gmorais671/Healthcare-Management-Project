import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_bloc.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_event.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(LoginRequested(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return isWide ? _WideLayout(this) : _NarrowLayout(this);
          },
        ),
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  final _LoginPageState state;
  const _WideLayout(this.state);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _LeftPanel()),
        SizedBox(width: 480, child: _FormPanel(state)),
      ],
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final _LoginPageState state;
  const _NarrowLayout(this.state);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 200, child: _LeftPanel(compact: true)),
          _FormPanel(state, compact: true),
        ],
      ),
    );
  }
}

class _LeftPanel extends StatelessWidget {
  final bool compact;
  const _LeftPanel({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D3D3A), Color(0xFF0A2E2C), Color(0xFF061E1D)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100, left: -100,
            child: _DecorativeCircle(size: 400),
          ),
          Positioned(
            bottom: -80, right: -80,
            child: _DecorativeCircle(size: 300),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF20B2AA), Color(0xFF0D7A75)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF20B2AA).withValues(alpha: 0.3),
                          blurRadius: 32,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Healthcare Management',
                    style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Acompanhamento de tratamento de idosos',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 15),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 56),
                    ...[
                      (Icons.assignment_outlined, 'Histórico completo de consultas'),
                      (Icons.medication_outlined, 'Controle de antecedentes e MUC'),
                      (Icons.trending_up_rounded, 'Evolução clínica em tempo real'),
                    ].map((item) => _FeatureItem(icon: item.$1, text: item.$2)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  final double size;
  const _DecorativeCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF20B2AA).withValues(alpha: 0.08)),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF20B2AA), size: 20),
          const SizedBox(width: 14),
          Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}

class _FormPanel extends StatelessWidget {
  final _LoginPageState state;
  final bool compact;
  const _FormPanel(this.state, {this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF13161E),
      padding: EdgeInsets.all(compact ? 24 : 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Form(
            key: state._formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bem-vindo de volta',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Entre com suas credenciais para continuar',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
                const SizedBox(height: 36),

                _buildLabel('E-mail'),
                TextFormField(
                  controller: state._emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('seu@email.com', Icons.email_outlined),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe o e-mail';
                    if (!v.contains('@')) return 'E-mail inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildLabel('Senha'),
                TextFormField(
                  controller: state._passwordCtrl,
                  obscureText: state._obscure,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('••••••••', Icons.lock_outline).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        state._obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.white38,
                      ),
                      onPressed: () => state.setState(() => state._obscure = !state._obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe a senha';
                    if (v.length < 6) return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, authState) {
                    final isLoading = authState is AuthLoading;
                    return SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: isLoading ? null : const LinearGradient(
                            colors: [Color(0xFF20B2AA), Color(0xFF0D7A75)],
                          ),
                          color: isLoading ? const Color(0xFF20B2AA).withValues(alpha: 0.5) : null,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: isLoading ? [] : [
                            BoxShadow(
                              color: const Color(0xFF20B2AA).withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: isLoading ? null : state._submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Entrar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<AuthBloc>().add(
                        const LoginRequested(
                          email: 'admin@healthcare.com',
                          password: '123456',
                        ),
                      );
                    },
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Modo Demonstração'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF20B2AA),
                      side: const BorderSide(color: Color(0xFF20B2AA)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
                const Center(
                  child: Text(
                    'Healthcare Management © 2025 · Todos os direitos reservados',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24),
      prefixIcon: Icon(icon, color: Colors.white38, size: 20),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF20B2AA)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
