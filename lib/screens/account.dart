import 'package:flutter/material.dart';
import '../widgets/common.dart';

class AccountForm extends StatefulWidget {
  const AccountForm(this.mode, {super.key});
  final String mode;
  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final form = GlobalKey<FormState>();
  String name = '', email = '', password = '', recovery = '';
  bool busy = false, hidden = true, resetDone = false;
  String? error;

  bool get edit => widget.mode == 'edit';
  bool get signup => widget.mode == 'signup';
  bool get reset => widget.mode == 'reset';

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    final s = context.store;
    setState(() {
      busy = true;
      error = null;
      resetDone = false;
    });
    try {
      if (edit) {
        final ok = await s.editUser(name.trim(), email.trim());
        if (!mounted) return;
        if (ok) {
          context.say('Profile updated');
          Navigator.pop(context);
        } else {
          setState(() {
            busy = false;
            error = s.errorMessage ?? 'Could not update profile.';
          });
        }
        return;
      }
      if (reset) {
        await s.resetPassword(email, recovery, password);
      } else if (signup) {
        await s.signUp(name, email, password, recoveryKeyword: recovery);
      } else {
        await s.signIn(email, password);
      }
      if (!mounted) return;
      if (reset) {
        setState(() {
          busy = false;
          resetDone = true;
        });
      } else {
        context.resetTo('/home');
      }
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        busy = false;
        error = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.store.user;
    final title =
        edit
            ? 'Edit profile'
            : signup
            ? 'Create your account'
            : reset
            ? 'Reset local password'
            : 'Welcome back';
    return PageFrame('Decision Maker', [
      Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reset)
              Image.asset('${art}auth_lock.png', height: 160)
            else
              Align(
                alignment: Alignment.centerLeft,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('${art}logo_mark.png', height: 76),
                ),
              ),
            gap,
            Text(title, style: context.type.headlineLarge),
            small,
            Text(
              edit
                  ? 'Your profile changes are saved in local SQLite storage.'
                  : reset
                  ? 'Offline recovery: enter your account email, your recovery keyword, and a new password. No external email is sent.'
                  : 'Sign in or create a local account to keep your decisions private on this device.',
            ),
            const SizedBox(height: 26),
            if (edit || signup) ...[
              TextFormField(
                initialValue: edit ? user.displayName : '',
                onChanged: (v) => name = v,
                validator: requiredText,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              gap,
            ],
            TextFormField(
              initialValue: edit || widget.mode == 'login' ? user.email : '',
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => email = v,
              validator: emailCheck,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            gap,
            if (signup || reset) ...[
              TextFormField(
                onChanged: (v) => recovery = v,
                validator:
                    (v) =>
                        (v ?? '').trim().length < 3
                            ? 'Use at least 3 characters'
                            : null,
                decoration: InputDecoration(
                  labelText: 'Recovery keyword',
                  hintText:
                      reset
                          ? 'Enter the keyword set at sign-up'
                          : 'e.g. Cairo (used for offline password reset)',
                  prefixIcon: const Icon(Icons.key_outlined),
                ),
              ),
              gap,
            ],
            if (!edit) ...[
              TextFormField(
                initialValue: widget.mode == 'login' ? 'demo1234' : '',
                obscureText: hidden,
                onChanged: (v) => password = v,
                validator:
                    (v) =>
                        (v ?? '').length < 6
                            ? 'Use at least 6 characters'
                            : null,
                decoration: InputDecoration(
                  labelText: reset ? 'New password' : 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: 'Show or hide password',
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => hidden = !hidden),
                  ),
                ),
              ),
              if (signup) ...[
                gap,
                TextFormField(
                  obscureText: hidden,
                  validator:
                      (v) => v == password ? null : 'Passwords must match',
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_reset),
                  ),
                ),
              ],
              if (!signup && !reset)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.open('/reset'),
                    child: const Text('Forgot password?'),
                  ),
                ),
            ],
            if (error != null) ...[
              gap,
              Panel(
                Text(
                  error!,
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            ],
            gap,
            if (busy)
              const Center(child: CircularProgressIndicator())
            else
              Primary(
                edit
                    ? 'Save profile'
                    : signup
                    ? 'Sign up'
                    : reset
                    ? 'Reset password'
                    : 'Log in',
                () {
                  if (email.isEmpty && (edit || widget.mode == 'login')) {
                    email = user.email;
                  }
                  if (edit && name.isEmpty) name = user.displayName;
                  if (widget.mode == 'login' && password.isEmpty) {
                    password = 'demo1234';
                  }
                  submit();
                },
              ),
            if (resetDone) ...[
              gap,
              const Panel(
                Text(
                  'Password updated locally. You can now sign in with your new password.',
                ),
              ),
            ],
            if (!edit)
              TextButton(
                onPressed: () {
                  if (signup || reset) {
                    Navigator.pop(context);
                  } else {
                    context.open('/signup');
                  }
                },
                child: Text(
                  signup || reset ? 'Back to login' : 'Create an account',
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}
