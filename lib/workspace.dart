import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'core/di/injection.dart';

void workspace(BuildContext c, [String page = 'Applications']) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => Workspace(page)));

class Workspace extends StatefulWidget {
  final String page;
  const Workspace(this.page, {super.key});
  @override
  State<Workspace> createState() => _Workspace();
}

class _Workspace extends State<Workspace> {
  final user = FirebaseAuth.instance.currentUser!;
  final api = Injection.apiClient.dio;
  final fields = <String, String>{};
  bool company = false, loading = true;
  String message = '';
  List rows = [];
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      company = (await user.getIdTokenResult()).claims?['company'] == true;
      if (widget.page == 'Applications')
        rows = (await api.get('/api/Applications')).data;
    } catch (_) {
      message = 'Could not load your workspace.';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> run(Future Function() action) async {
    setState(() => loading = true);
    try {
      await action();
      message = 'Saved';
    } catch (_) {
      message = 'Request failed. Please try again.';
    }
    if (mounted) await refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.page)),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(user.email ?? ''),
        Text(company ? 'Company' : 'Candidate'),
        if (loading) const LinearProgressIndicator(),
        Text(message),
        if (widget.page == 'Settings' || widget.page == 'Account') ...[
          TextFormField(
            initialValue: user.displayName,
            decoration: const InputDecoration(labelText: 'Display name'),
            onChanged: (v) => fields['name'] = v,
          ),
          FilledButton(
            onPressed: loading
                ? null
                : () => run(
                    () => user.updateDisplayName(
                      fields['name'] ?? user.displayName,
                    ),
                  ),
            child: const Text('Save name'),
          ),
          TextButton(
            onPressed: loading
                ? null
                : () => run(
                    () => FirebaseAuth.instance.sendPasswordResetEmail(
                      email: user.email!,
                    ),
                  ),
            child: const Text('Send password reset email'),
          ),
        ] else if (widget.page == 'Help & Support')
          const Text(
            'Open a job to apply. Attach a PDF smaller than 10 MB. Check Applications for decisions. To reset your password, open Settings.',
          )
        else if (widget.page == 'About Hirevo')
          const Text('Hirevo connects candidates and employers.')
        else ...[
          if (company)
            ExpansionTile(
              title: const Text('Post a job'),
              children: [
                for (final field in [
                  'title',
                  'company',
                  'location',
                  'type',
                  'category',
                  'experience',
                  'description',
                ])
                  TextField(
                    decoration: InputDecoration(labelText: field),
                    onChanged: (v) => fields[field] = v.trim(),
                  ),
                FilledButton(
                  onPressed: loading
                      ? null
                      : () {
                          if (fields.length < 7 ||
                              fields.values.any((v) => v.isEmpty)) {
                            setState(() => message = 'Complete all fields.');
                            return;
                          }
                          run(() => api.post('/api/jobs', data: fields));
                        },
                  child: const Text('Publish'),
                ),
              ],
            ),
          if (rows.isEmpty && !loading) const Text('No applications yet.'),
          for (final a in rows)
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(a['job']?['title'] ?? 'Job'),
                    subtitle: Text("${a['email']} · ${a['status']}"),
                  ),
                  if (company && a['job']?['owner'] == user.uid)
                    Wrap(
                      children: [
                        for (final status in [
                          'Accepted',
                          'Rejected',
                          'Pending',
                        ])
                          TextButton(
                            onPressed: loading
                                ? null
                                : () => run(
                                    () => api.put(
                                      "/api/Applications/${a['id']}/status",
                                      queryParameters: {'status': status},
                                    ),
                                  ),
                            child: Text(status),
                          ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ],
    ),
  );
}
