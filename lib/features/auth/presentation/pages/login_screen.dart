import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';
import '../../data/datasources/auth_service.dart';
import '../../../video_call/presentation/pages/meeting_list_screen.dart';
import '../../../../shared/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _showDemoCredentials = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with demo credentials for easy testing
    _emailController.text = 'demo@example.com';
    _passwordController.text = 'password123';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _showDemoCredentials ? Icons.visibility_off : Icons.info,
            ),
            onPressed: () {
              setState(() {
                _showDemoCredentials = !_showDemoCredentials;
              });
            },
            tooltip: 'Show/Hide Demo Credentials',
          ),
        ],
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.isAuthenticated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Welcome ${state.user?.fullName}!'),
                backgroundColor: AppTheme.greenColor,
                duration: const Duration(seconds: 2),
              ),
            );

            // Navigate to meeting list after successful login
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const MeetingListScreen(),
              ),
            );
          } else if (state.hasError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppTheme.redColor,
                action: SnackBarAction(
                  label: 'Dismiss',
                  textColor: AppTheme.whiteColor,
                  onPressed: () {
                    context.read<AuthCubit>().clearError();
                  },
                ),
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const Icon(
                  Icons.video_call,
                  size: 80,
                  color: AppTheme.blueColor,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Video Chat App',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Demo Authentication',
                  style: TextStyle(fontSize: 16, color: AppTheme.greyColor),
                ),
                const SizedBox(height: 40),

                // Demo credentials display
                if (_showDemoCredentials) ...[
                  Card(
                    color: AppTheme.blueColor.withValues(alpha: 0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Demo Credentials:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...AuthService.getDemoCredentials().map((email) {
                            final password =
                                email == 'demo@example.com'
                                    ? 'password123'
                                    : email == 'test@test.com'
                                    ? '123456'
                                    : email == 'admin@admin.com'
                                    ? 'admin123'
                                    : 'user123';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                '$email / $password',
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                    hintText: 'Enter demo email',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: const OutlineInputBorder(),
                    hintText: 'Enter demo password',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.isLoading ? null : _handleLogin,
                        child:
                            state.isLoading
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppTheme.whiteColor,
                                    ),
                                  ),
                                )
                                : const Text('Login'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Use any of the demo credentials above',
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
