import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'main.dart' show CcatColors, SiteFooter, SiteHeader;

class ContactPage extends StatefulWidget {
  const ContactPage({
    required this.isEnglish,
    required this.onLanguageChanged,
    super.key,
  });

  final bool isEnglish;
  final ValueChanged<bool> onLanguageChanged;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  String? _interest;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your message is ready. Contact form delivery is not connected yet.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 900;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SiteHeader(
              isEnglish: widget.isEnglish,
              onLanguageSelected: widget.onLanguageChanged,
              currentIndex: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1600),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            isNarrow ? 24 : 56,
                            isNarrow ? 56 : 112,
                            isNarrow ? 24 : 56,
                            isNarrow ? 72 : 112,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final compact = constraints.maxWidth < 760;
                              final intro = _ContactIntroduction(
                                compact: compact,
                              );
                              final form = _ContactForm(
                                formKey: _formKey,
                                interest: _interest,
                                onInterestChanged: (value) =>
                                    setState(() => _interest = value),
                                onSubmit: _submit,
                                compact: compact,
                              );

                              if (isNarrow) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    intro,
                                    const SizedBox(height: 52),
                                    form,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: intro),
                                  const SizedBox(width: 72),
                                  Expanded(flex: 6, child: form),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SiteFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactIntroduction extends StatelessWidget {
  const _ContactIntroduction({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get Connected',
          style: TextStyle(
            color: CcatColors.textPrimary,
            fontSize: compact ? 38 : 58,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -2.1,
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Text(
            'We’re always open to new collaborations and partnerships. Reach '
            'out to our team to get involved with our programs, share a case '
            'study or to propose new ideas.',
            style: TextStyle(
              color: CcatColors.textPrimary,
              fontSize: compact ? 18 : 21,
              height: 1.55,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 48),
        const _ContactPerson(
          name: 'Lidia Vajda',
          role: 'Communications & Program Manager',
          email: 'lidia@creativemigration.org',
        ),
        const SizedBox(height: 32),
        const _ContactPerson(
          name: 'Korakot “Anji” Bartley',
          role: 'Communications & Program Assistant',
          email: 'anji@creativemigration.org',
        ),
      ],
    );
  }
}

class _ContactPerson extends StatelessWidget {
  const _ContactPerson({
    required this.name,
    required this.role,
    required this.email,
  });

  final String name;
  final String role;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            color: CcatColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          role,
          style: const TextStyle(
            color: CcatColors.textMuted,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          link: true,
          child: InkWell(
            onTap: () => launchUrl(Uri(scheme: 'mailto', path: email)),
            child: Text(
              email,
              style: const TextStyle(
                color: CcatColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactForm extends StatelessWidget {
  const _ContactForm({
    required this.formKey,
    required this.interest,
    required this.onInterestChanged,
    required this.onSubmit,
    required this.compact,
  });

  final GlobalKey<FormState> formKey;
  final String? interest;
  final ValueChanged<String?> onInterestChanged;
  final VoidCallback onSubmit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final nameFields = compact
        ? const Column(
            children: [
              _ContactInput(
                hint: 'First Name',
                textCapitalization: TextCapitalization.words,
              ),
              SizedBox(height: 18),
              _ContactInput(
                hint: 'Last Name',
                textCapitalization: TextCapitalization.words,
              ),
            ],
          )
        : const Row(
            children: [
              Expanded(
                child: _ContactInput(
                  hint: 'First Name',
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              SizedBox(width: 18),
              Expanded(
                child: _ContactInput(
                  hint: 'Last Name',
                  textCapitalization: TextCapitalization.words,
                ),
              ),
            ],
          );

    return Form(
      key: formKey,
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FieldLabel('Name'),
            nameFields,
            const SizedBox(height: 24),
            const _FieldLabel('Email', requiredField: true),
            const _ContactInput(
              hint: 'name@domain.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: [AutofillHints.email],
              validator: _validateEmail,
            ),
            const SizedBox(height: 24),
            const _FieldLabel('Message', requiredField: true),
            const _ContactInput(
              hint: 'How can we collaborate?',
              minLines: 5,
              maxLines: 8,
              validator: _validateRequired,
            ),
            const SizedBox(height: 24),
            const _FieldLabel('Interested in'),
            DropdownButtonFormField<String>(
              initialValue: interest,
              isExpanded: true,
              decoration: _inputDecoration(hint: 'Select an option'),
              items: const [
                DropdownMenuItem(
                  value: 'Collaboration',
                  child: Text('Collaboration'),
                ),
                DropdownMenuItem(value: 'Programs', child: Text('Programs')),
                DropdownMenuItem(
                  value: 'Partnerships',
                  child: Text('Partnerships'),
                ),
                DropdownMenuItem(value: 'Other', child: Text('Other')),
              ],
              onChanged: onInterestChanged,
            ),
            const SizedBox(height: 28),
            OutlinedButton(
              onPressed: onSubmit,
              style: OutlinedButton.styleFrom(
                foregroundColor: CcatColors.textPrimary,
                side: const BorderSide(
                  color: CcatColors.textPrimary,
                  width: 1.5,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 34,
                  vertical: 15,
                ),
                minimumSize: const Size(150, 56),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.requiredField = false});

  final String text;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (requiredField)
              const TextSpan(
                text: ' (required)',
                style: TextStyle(
                  color: CcatColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
        style: const TextStyle(
          color: CcatColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ContactInput extends StatelessWidget {
  const _ContactInput({
    required this.hint,
    this.keyboardType,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.minLines = 1,
    this.maxLines = 1,
    this.validator,
  });

  final String hint;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final int minLines;
  final int? maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: hint,
      textField: true,
      child: TextFormField(
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        textCapitalization: textCapitalization,
        minLines: minLines,
        maxLines: maxLines,
        validator: validator,
        decoration: _inputDecoration(hint: hint),
      ),
    );
  }
}

InputDecoration _inputDecoration({required String hint}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: CcatColors.textMuted),
    filled: true,
    fillColor: CcatColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: CcatColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: CcatColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: CcatColors.coral, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Colors.redAccent, width: 2),
    ),
  );
}

String? _validateRequired(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  return null;
}

String? _validateEmail(String? value) {
  final requiredError = _validateRequired(value);
  if (requiredError != null) return requiredError;
  final email = value!.trim();
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}
