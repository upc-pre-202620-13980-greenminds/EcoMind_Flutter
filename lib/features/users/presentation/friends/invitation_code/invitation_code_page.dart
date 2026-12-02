import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/invitation_code.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_code/invitation_code_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

// Invitation code of the student app: the code of the user, to copy it or share it
class InvitationCodePage extends StatefulWidget {
  final InvitationCodeViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  State<InvitationCodePage> createState() => _InvitationCodePageState();
}

class _InvitationCodePageState extends State<InvitationCodePage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadCode();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  // The code goes with its space, so it matches what the friend types in "Have a code?"
  String shareText(String code) {
    return AppLocalizations.of(context)
        .invitationCodeShareText(InvitationCode.display(code));
  }

  Future<void> copy(String code) async {
    await Clipboard.setData(ClipboardData(text: shareText(code)));
    widget.viewModel.onCopied();
  }

  // The system share sheet; on tablets it opens next to the button that was pressed
  Future<void> share(BuildContext buttonContext, String code) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: shareText(code),
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.invitationCodeTitle,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final state = viewModel.state;
          final code = state.code;

          if (code == null) {
            if (state.errorMessage != null) {
              return TabError(onRetry: viewModel.loadCode);
            }
            return Center(
              child: CircularProgressIndicator(semanticsLabel: l10n.loading),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(
                  l10n.invitationCodeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),
                _CodeBox(code: code),
                if (state.isCopied)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        l10n.invitationCodeCopied,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 40),
                PillButton(
                  text: l10n.invitationCodeCopy,
                  onPressed: () => copy(code),
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (buttonContext) => PillButton(
                    text: l10n.invitationCodeShare,
                    onPressed: () => share(buttonContext, code),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const new({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    // The screen reader reads the code letter by letter
    return Semantics(
      label: l10n.invitationCodeDescription(code.split('').join(' ')),
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          spacing: 12,
          children: [
            Text(
              l10n.invitationCodeLabel,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              InvitationCode.display(code),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 28,
                letterSpacing: 2,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
