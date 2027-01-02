import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../store.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'common.dart';
import 'panel.dart';

void openAdmin(BuildContext context, Store store) => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => store.admin.signedIn ? AdminPanel(store) : AdminLogin(store)));

/// Faqja e GitHub-it hapet me emrin, afatin dhe lejen e plotësuar.
final _newKey = Uri.parse('https://github.com/settings/personal-access-tokens/new'
    '?name=MegaTools%20Admin&target_name=BesnikBegunca&expires_in=365&contents=write');

class AdminLogin extends StatefulWidget {
  const AdminLogin(this.store, {super.key});
  final Store store;

  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  final _key = TextEditingController();

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    if (_key.text.trim().isEmpty) return toast(context, 'Ngjite çelësin e GitHub-it.');
    await widget.store.admin.signIn(_key.text);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => AdminPanel(widget.store)));
  }

  @override
  Widget build(BuildContext context) => AdminPage(
        title: 'Hyrja e dyqanit',
        bottom: SaveButton('Hyr', _enter, busy: 'Po hyn…'),
        children: [
          Text('Kjo pjesë është vetëm për pronarin e dyqanit. Këtu shtohen produktet, fotot dhe çmimet.',
              style: type(16, color: inkSoft, height: 1.5)),
          const SizedBox(height: 16),
          AdminBox(title: 'Çelësi', children: [
            AdminField('Çelësi i GitHub-it', _key,
                hint: 'github_pat_…', obscure: true, capital: TextCapitalization.none),
            Text('Ruhet vetëm në Keychain të këtij telefoni.', style: type(14, color: muted)),
          ]),
          AdminBox(title: 'Nuk e ke çelësin?', children: [
            for (final (i, s) in const [
              'Hap GitHub-in me butonin poshtë.',
              'Te Repository access zgjidh “Only select repositories” dhe repon e dyqanit.',
              'Te Permissions kontrollo që Contents të jetë “Read and write”.',
              'Shtyp Generate token, kopjoje dhe ngjite këtu.',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 22, child: Text('${i + 1}.', style: type(15, w: 800))),
                  Expanded(child: Text(s, style: type(15, height: 1.4))),
                ]),
              ),
            const SizedBox(height: 4),
            BigButton('Krijo çelësin në GitHub',
                color: tile, onPressed: () => launchUrl(_newKey, mode: LaunchMode.externalApplication)),
          ]),
        ],
      );
}
