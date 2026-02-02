import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/settings_bloc/settings_bloc.dart';
import 'package:think/bloc/settings_bloc/settings_event.dart';
import 'package:think/bloc/settings_bloc/settings_state.dart';
import 'package:think/main.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/ui/login/login_screen.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/user_avatar.dart';

class SettingsScreen extends StatefulWidget {
  static const settingsUrl = '/settings';

  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsBloc _settingsBloc;
  final _formKey = GlobalKey<FormState>();
  final _imageUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    _settingsBloc = SettingsBloc(repo: AllArticlesImpl());
    _settingsBloc.add(LoadSettingsEvent());
  }

  @override
  void dispose() {
    _settingsBloc.close();
    _imageUrlController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      _settingsBloc.add(UpdateProfileEvent(
        imageUrl: _imageUrlController.text.trim(),
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        email: _emailController.text.trim(),
      ));
    }
  }

  void _changePassword() {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a new password'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }
    _settingsBloc.add(ChangePasswordEvent(newPassword: password));
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _settingsBloc.add(LogoutEvent());
            },
            child: Text(
              'Logout',
              style: TextStyle(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _settingsBloc,
      child: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsLoadedState) {
            _imageUrlController.text = state.imageUrl ?? '';
            _usernameController.text = state.username ?? '';
            _bioController.text = state.bio ?? '';
            _emailController.text = state.email ?? '';
          } else if (state is SettingsUpdateSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.primary500,
              ),
            );
            // Reload settings to get back to loaded state
            _settingsBloc.add(LoadSettingsEvent());
          } else if (state is SettingsPasswordChangedState) {
            _passwordController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Password changed successfully'),
                backgroundColor: AppColors.primary500,
              ),
            );
          } else if (state is SettingsErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          } else if (state is SettingsNoInternetState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No internet connection'),
                backgroundColor: AppColors.error500,
              ),
            );
          } else if (state is SettingsLoggedOutState) {
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              LoginScreen.loginUrl,
              (route) => false,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SettingsLoadingState;
          final isUpdating = state is SettingsUpdatingState;

          return Scaffold(
            backgroundColor: AppColors.scaffold_background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: Text(
                'Settings',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontFamily: ThinkFontFamily.robotoMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            body: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary500,
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Picture Preview
                          Center(
                            child: Column(
                              children: [
                                UserAvatar(
                                  imageUrl: _imageUrlController.text.isNotEmpty
                                      ? _imageUrlController.text
                                      : null,
                                  username: _usernameController.text.isNotEmpty
                                      ? _usernameController.text
                                      : 'User',
                                  radius: 50,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _usernameController.text.isNotEmpty
                                      ? _usernameController.text
                                      : 'Username',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: ThinkFontFamily.robotoMedium,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Profile Section
                          _buildSectionHeader('Profile Information'),
                          const SizedBox(height: 16),

                          // Image URL Field
                          _buildTextField(
                            controller: _imageUrlController,
                            label: 'Profile Picture URL',
                            hint: 'https://example.com/image.jpg',
                            prefixIcon: Icons.image_outlined,
                            onChanged: (value) => setState(() {}),
                          ),
                          const SizedBox(height: 16),

                          // Username Field
                          _buildTextField(
                            controller: _usernameController,
                            label: 'Username',
                            hint: 'Enter username',
                            prefixIcon: Icons.person_outline,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Username is required';
                              }
                              return null;
                            },
                            onChanged: (value) => setState(() {}),
                          ),
                          const SizedBox(height: 16),

                          // Bio Field
                          _buildTextField(
                            controller: _bioController,
                            label: 'Bio',
                            hint: 'Tell us about yourself',
                            prefixIcon: Icons.info_outline,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),

                          // Email Field
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'Enter email',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email is required';
                              }
                              if (!value.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Update Profile Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isUpdating ? null : _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary500,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: isUpdating
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Update Profile',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: ThinkFontFamily.robotoMedium,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Divider
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 24),

                          // Password Section
                          _buildSectionHeader('Change Password'),
                          const SizedBox(height: 16),

                          // Password Field
                          _buildTextField(
                            controller: _passwordController,
                            label: 'New Password',
                            hint: 'Enter new password',
                            prefixIcon: Icons.lock_outline,
                            obscureText: !_showPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.textTertiary,
                              ),
                              onPressed: () {
                                setState(() {
                                  _showPassword = !_showPassword;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Change Password Button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: isUpdating ? null : _changePassword,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary500,
                                side: const BorderSide(color: AppColors.primary500),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Change Password',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: ThinkFontFamily.robotoMedium,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Divider
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 24),

                          // Logout Section
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(Icons.logout),
                              label: const Text('Logout'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error500,
                                side: const BorderSide(color: AppColors.error500),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        fontFamily: ThinkFontFamily.robotoMedium,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    int maxLines = 1,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
            fontFamily: ThinkFontFamily.robotoMedium,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.textTertiary),
            prefixIcon: Icon(prefixIcon, color: AppColors.textTertiary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.slate200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.slate200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.primary500, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.error500),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}
