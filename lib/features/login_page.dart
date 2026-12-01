import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/finance_store.dart';
import '../ui/app_icon.dart';
import '../ui/common.dart';

/// Full-window image backdrop with native Flutter branding and interactive form.
const _designWidth = 1672.0;
const _designHeight = 941.0;
const _cardWhite = Color(0xfff8f9fe);
const _navy = Color(0xff142f61);
const _red = Color(0xffc20d2a);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.store});

  final FinanceStore store;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _busy = false;
  String? _error;
  bool _setupHasError = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (widget.store.needsAccount) {
        throw const FinanceError(
          'This computer has no configured Admin account. Contact the system maintainer.',
        );
      }
      await widget.store.signIn(_username.text, _password.text);
      _password.clear();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    String name,
    String icon,
    TextEditingController controller, {
    bool password = false,
  }) => TextField(
    key: ValueKey(name),
    controller: controller,
    enabled: !_busy && !widget.store.needsAccount,
    obscureText: password && !_showPassword,
    autofillHints: name == 'Username'
        ? const [AutofillHints.username]
        : const [AutofillHints.password],
    textInputAction: password ? TextInputAction.done : TextInputAction.next,
    onSubmitted: (_) {
      if (password) _submit();
    },
    style: const TextStyle(color: Color(0xff29374e), fontSize: 20),
    decoration: InputDecoration(
      hintText: name,
      hintStyle: const TextStyle(color: Color(0xff697182), fontSize: 19),
      filled: true,
      fillColor: const Color(0xfffafbff),
      prefixIcon: AppIcon(icon, size: 26, color: Color(0xff586377)),
      suffixIcon: password
          ? IconButton(
              tooltip: _showPassword ? 'Hide password' : 'Show password',
              onPressed: () => setState(
                () => _showPassword = !_showPassword,
              ),
              icon: AppIcon(
                _showPassword ? 'eye' : 'eye-off',
                size: 24,
                color: const Color(0xff586377),
              ),
            )
          : null,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xffc7cfde)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(
          color: Color(0xffc4cddd),
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: _navy, width: 2),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffe6ecfb),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final sx = constraints.maxWidth / _designWidth;
        final sy = constraints.maxHeight / _designHeight;
        final scale = sx < sy ? sx : sy;
        final setup = widget.store.needsAccount;
        final showMessage = _error != null;
        final cardHeight = setup ? (_setupHasError ? 750.0 : 700.0) : showMessage ? 665.0 : 605.0;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Image.asset(
                  'assets/login-background.png',
                  key: const ValueKey('login-native-background'),
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Positioned(
              left: 94 * sx,
              top: 90 * sy,
              width: 108 * scale,
              height: 108 * scale,
              child: Image.asset(
                'assets/ncsc-logo-transparent.png',
                key: const ValueKey('login-agency-logo'),
                fit: BoxFit.contain,
              ),
            ),
            // Keep text and controls uniformly scaled, independently of the
            // edge-to-edge decorative background and image layers.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, inner) => Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 950 * sx,
                      height: 590 * sy,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: 950,
                          height: 590,
                          child: Stack(children: [
              const Positioned(
                left: 220,
                top: 98,
                width: 330,
                height: 115,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Republic of the Philippines', maxLines: 1, softWrap: false, style: TextStyle(color: Colors.white, fontSize: 20)),
                      SizedBox(height: 6),
                      Text('NATIONAL COMMISSION\nOF SENIOR CITIZENS', maxLines: 2, softWrap: false, style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800, height: 1.2)),
                    ],
                  ),
                ),
              ),
              const Positioned(left: 558, top: 105, width: 2, height: 73, child: VerticalDivider(color: Colors.white, width: 2, thickness: 2)),
              const Positioned(left: 586, top: 122, width: 360, height: 55, child: Text('Regional Office I', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w800))),
              Positioned(left: 93, top: 272, width: 570, height: 62, child: ClipPath(
                clipper: _BannerClipper(),
                child: Container(
                  decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xffe5132c), Color(0xff72223c)])),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: const Row(children: [
                    AppIcon('database', size: 34, color: Colors.white),
                    SizedBox(width: 18),
                    Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Budget and Finance System', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)))),
                  ]),
                ),
              )),
              const Positioned(
                left: 92,
                top: 340,
                width: 845,
                height: 190,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Statement of Allotments,\nObligations, and Balances\nManagement System',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                      fontWeight: FontWeight.w800,
                      height: 1.06,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
              const Positioned(left: 94, top: 536, width: 800, height: 48, child: Text('Budgeting  •  Disbursement  •  Accounting  •  Reporting', style: TextStyle(color: Color(0xffdce6fb), fontSize: 25))),

                          ]),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 1014 * sx,
                      top: ((_designHeight - cardHeight) / 2) * sy,
                      width: 520 * sx,
                      height: cardHeight * sy,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 520,
                          height: cardHeight,
                          child: setup ? _AdminSetupCard(
                            store: widget.store,
                            onErrorChanged: (hasError) {
                              if (mounted && _setupHasError != hasError) {
                                setState(() => _setupHasError = hasError);
                              }
                            },
                          ) : Stack(children: [
              Positioned(left: 0, top: 0, width: 520, height: cardHeight, child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: _cardWhite, borderRadius: BorderRadius.circular(42), boxShadow: const [
                  BoxShadow(color: Color(0x30304c92), blurRadius: 40, offset: Offset(0, 20)),
                ]),
              )),
              Positioned(left: 212, top: 40, width: 96, height: 96, child: Container(
                decoration: const BoxDecoration(color: Color(0xffe8edf7), shape: BoxShape.circle),
                child: const Center(
                  child: AppIcon('user-round', size: 52, color: _navy),
                ),
              )),
              Positioned(left: 35, top: showMessage ? 595 : 535, width: 450, height: 35, child: const Row(children: [
                Expanded(child: Divider(color: Color(0xffaab5c9))),
                Expanded(flex: 8, child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: FittedBox(fit: BoxFit.scaleDown, child: Text('For authorized NCSC personnel only', style: TextStyle(color: Color(0xff545f73), fontSize: 19))))),
                Expanded(child: Divider(color: Color(0xffaab5c9))),
              ])),
              const Positioned(
                left: 35,
                top: 150,
                width: 450,
                height: 52,
                child: ColoredBox(
                  color: _cardWhite,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                      'Welcome',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Color(0xff102e60),
                      ),
                    ),
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 35,
                top: 219,
                width: 450,
                height: 43,
                child: ColoredBox(
                  color: _cardWhite,
                  child: Center(
                    child: Text(
                      'Log In to your Account',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 23,
                        color: Color(0xff545f73),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 35,
                top: 282,
                width: 450,
                height: 72,
                child: _field('Username', 'user-round', _username),
              ),
              Positioned(
                left: 35,
                top: 369,
                width: 450,
                height: 72,
                child: _field(
                  'Password',
                  'lock',
                  _password,
                  password: true,
                ),
              ),

              if (showMessage)
                Positioned(
                  left: 35,
                  top: 447,
                  width: 450,
                  height: 56,
                  child: Center(
                    child: Text(
                      widget.store.needsAccount
                          ? 'No Admin account is configured on this computer. '
                              'Complete the initial administrator setup.'
                          : _error!,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _red,
                        backgroundColor: _cardWhite,
                      ),
                    ),
                  ),
                ),

              Positioned(
                left: 80,
                top: showMessage ? 510 : 458,
                width: 360,
                height: 54,
                child: HoverScaleButton(
                  enabled: !_busy,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xffdf102f), Color(0xffa90a25)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: FilledButton.icon(
                      key: const ValueKey('login-submit'),
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        elevation: 0,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: _busy
                          ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.3,
                                color: Colors.white,
                              ),
                            )
                          : const AppIcon('log-in', size: 21),
                      label: const Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _BannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()..moveTo(0, 0)..lineTo(s.width, 0)..lineTo(s.width - 20, s.height)..lineTo(0, s.height)..close();
  @override
  bool shouldReclip(covariant _BannerClipper oldClipper) => false;
}


class _AdminSetupCard extends StatefulWidget {
  const _AdminSetupCard({required this.store, required this.onErrorChanged});
  final FinanceStore store;
  final ValueChanged<bool> onErrorChanged;

  @override
  State<_AdminSetupCard> createState() => _AdminSetupCardState();
}

class _AdminSetupCardState extends State<_AdminSetupCard> {
  final name = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool busy = false, showPassword = false, showConfirmation = false;
  String? error;

  @override
  void dispose() {
    for (final c in [name, username, password, confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  void setError(String? message) {
    setState(() => error = message);
    widget.onErrorChanged(message != null);
  }

  Future<void> save() async {
    if (busy) return;
    final fullName = name.text.trim();
    final user = username.text.trim();
    final secret = password.text;
    if (fullName.isEmpty || fullName.length > 120 ||
        user.length > 64 ||
        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$').hasMatch(user)) {
      setError('Enter a full name and valid username.');
      return;
    }
    if (secret.length < 12) {
      setError('Password must contain at least 12 characters.');
      return;
    }
    if (secret != confirmation.text) {
      setError('Passwords do not match.');
      return;
    }
    setState(() => busy = true);
    setError(null);
    try {
      await widget.store.createOwner(fullName, user, secret);
      if (!mounted) return;
      setState(() => busy = false);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        setError(friendlyError(e));
      }
    }
  }

  Widget field(String label, String id, TextEditingController controller,
      {bool secret = false, bool visible = false, VoidCallback? toggle}) =>
    SizedBox(
      height: 64,
      child: TextField(
        key: ValueKey('setup-$id'),
        controller: controller,
        onChanged: (_) { if (error != null) setError(null); },
        enabled: !busy,
        obscureText: secret && !visible,
        autocorrect: !secret,
        enableSuggestions: !secret,
        textInputAction: id == 'confirm' ? TextInputAction.done : TextInputAction.next,
        onSubmitted: (_) { if (id == 'confirm') save(); },
        style: const TextStyle(color: Color(0xff29374e), fontSize: 20),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Color(0xff697182), fontSize: 19),
          filled: true,
          fillColor: const Color(0xfffafbff),
          prefixIcon: AppIcon(secret ? 'lock' : 'user-round', size: 26,
            color: const Color(0xff586377)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: Color(0xffc7cfde)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: Color(0xffc4cddd), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: _navy, width: 2),
          ),
          suffixIcon: secret ? IconButton(
            tooltip: visible ? 'Hide $label' : 'Show $label',
            onPressed: busy ? null : toggle,
            icon: AppIcon(visible ? 'eye' : 'eye-off', size: 24,
              color: const Color(0xff586377)),
          ) : null,
        ),
      ),
    );

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('admin-setup-card'),
    decoration: BoxDecoration(
      color: _cardWhite,
      borderRadius: BorderRadius.circular(42),
      boxShadow: const [
        BoxShadow(color: Color(0x30304c92), blurRadius: 40, offset: Offset(0, 20)),
      ],
    ),
    padding: const EdgeInsets.fromLTRB(35, 30, 35, 26),
    child: SingleChildScrollView(
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Container(
          width: 86, height: 86,
          decoration: const BoxDecoration(color: Color(0xffe8edf7), shape: BoxShape.circle),
          child: const Center(child: AppIcon('user-round', size: 46, color: _navy)),
        )),
        const SizedBox(height: 14),
        const FittedBox(fit: BoxFit.scaleDown, child: Text(
          'Admin Account Setup',
          style: TextStyle(color: Color(0xff102e60), fontSize: 34, fontWeight: FontWeight.w800),
        )),
        const SizedBox(height: 8),
        const Text('Set up your administrator account',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, color: Color(0xff545f73))),
        const SizedBox(height: 36),
        field('Full Name', 'name', name),
        const SizedBox(height: 12),
        field('Username', 'username', username),
        const SizedBox(height: 12),
        field('Password', 'password', password, secret: true,
          visible: showPassword, toggle: () => setState(() => showPassword = !showPassword)),
        const SizedBox(height: 12),
        field('Confirm Password', 'confirm', confirmation, secret: true,
          visible: showConfirmation, toggle: () => setState(() => showConfirmation = !showConfirmation)),
        if (error != null) ...[
          const SizedBox(height: 8),
          SizedBox(height: 42, child: Center(child: Text(
            error!, key: const ValueKey('setup-error'), maxLines: 2,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _red, fontSize: 16),
          ))),
        ],
        const SizedBox(height: 20),
        Center(child: SizedBox(width: 360, height: 54,
          child: HoverScaleButton(enabled: !busy, child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xffdf102f), Color(0xffa90a25)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: FilledButton.icon(
              key: const ValueKey('setup-save'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                elevation: 0, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: busy ? null : save,
              icon: busy ? const SizedBox(width: 23, height: 23,
                child: CircularProgressIndicator(strokeWidth: 2.3, color: Colors.white))
                : const AppIcon('user-round', size: 21),
              label: Text(busy ? 'CREATING…' : 'CREATE ACCOUNT',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
          )),
        )),
        const SizedBox(height: 24),
        const Row(children: [
          Expanded(child: Divider(color: Color(0xffaab5c9))),
          Expanded(flex: 8, child: Padding(padding: EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(
              'For authorized NCSC personnel only',
              style: TextStyle(color: Color(0xff545f73), fontSize: 19))))),
          Expanded(child: Divider(color: Color(0xffaab5c9))),
        ]),
      ],
      ),
    ),
  );
}
