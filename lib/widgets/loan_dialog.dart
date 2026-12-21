import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/contact_repository.dart';
import '../models/loan_recipient.dart';
import '../services/api_service.dart';
import '../services/translation_service.dart';
import '../utils/search_text.dart';

/// Longest name accepted for a person typed in the dialog.
const _personNameMaxLength = 100;

/// Known people proposed at most while a name is being typed.
const _maxProposals = 3;

/// Asks who the book is lent to: a borrower contact, a connected peer, or a
/// name typed on the spot. Pops the [LoanRecipient], or null when cancelled.
class LoanDialog extends StatefulWidget {
  /// Shown above the choice when the page behind does not name the book.
  final String? bookTitle;

  const LoanDialog({super.key, this.bookTitle});

  @override
  State<LoanDialog> createState() => _LoanDialogState();
}

class _LoanDialogState extends State<LoanDialog> {
  List<LoanRecipient> _recipients = [];
  LoanRecipient? _selectedRecipient;
  bool _isLoading = true;
  final _nameController = TextEditingController();
  final _knownFieldKey = GlobalKey<FormFieldState<LoanRecipient>>();

  @override
  void initState() {
    super.initState();
    _fetchRecipients();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _typedName =>
      _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String _nameKey(String name) =>
      foldForSearch(name.trim().replaceAll(RegExp(r'\s+'), ' '));

  /// Known people whose name contains the typed one, same names first.
  List<LoanRecipient> get _proposals {
    final key = _nameKey(_typedName);
    if (key.isEmpty) return const [];
    final same = <LoanRecipient>[];
    final close = <LoanRecipient>[];
    for (final recipient in _recipients) {
      final known = _nameKey(recipient.displayName);
      if (known == key) {
        same.add(recipient);
      } else if (known.contains(key)) {
        close.add(recipient);
      }
    }
    // Every same name stays: hiding one would leave it out of reach while
    // the typed name is refused.
    return [...same, ...close.take(math.max(0, _maxProposals - same.length))];
  }

  /// A contact already has the typed name: creating a second one would split
  /// their loans. A peer of that name is another kind of entry, only proposed.
  bool get _typedNameIsKnown {
    final key = _nameKey(_typedName);
    return _recipients.any(
      (r) => r is ContactRecipient && _nameKey(r.displayName) == key,
    );
  }

  /// What the confirm button would return, null when it has to stay off.
  LoanRecipient? get _choice {
    if (_selectedRecipient != null) return _selectedRecipient;
    if (_isLoading || _typedName.isEmpty || _typedNameIsKnown) return null;
    return NewContactRecipient(_typedName);
  }

  void _confirm() {
    final choice = _choice;
    if (choice != null) Navigator.pop(context, choice);
  }

  void _onKnownChanged(LoanRecipient? recipient) {
    setState(() {
      _selectedRecipient = recipient;
      if (recipient != null) _nameController.clear();
    });
  }

  void _onNameChanged(String _) {
    // The two fields exclude each other: the last one used wins.
    if (_selectedRecipient != null) {
      _knownFieldKey.currentState?.didChange(null);
    }
    setState(() {});
  }

  Future<void> _fetchRecipients() async {
    final contactRepo = Provider.of<ContactRepository>(context, listen: false);
    final List<LoanRecipient> combined = [];

    // 1. Fetch borrower contacts (always works -- same as before)
    try {
      final contacts = await contactRepo.getContacts(type: 'borrower');
      combined.addAll(contacts.map(ContactRecipient.new));
    } catch (e) {
      debugPrint('Failed to fetch borrower contacts: $e');
    }

    // 2. Fetch connected peers (best-effort, may fail if server not ready)
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final response = await apiService.getPeers();
      if (response.statusCode == 200) {
        final List<dynamic> peers = response.data['data'] ?? [];
        for (final p in peers) {
          if (p['connection_status'] == 'accepted') {
            combined.add(
              PeerRecipient(
                peerId: p['id'] as int,
                name: (p['name'] ?? '') as String,
                peerDisplayName: p['display_name'] as String?,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch peers for loan dialog: $e');
    }

    if (mounted) {
      setState(() {
        _recipients = combined;
        _isLoading = false;
      });
    }
  }

  Widget _recipientRow(LoanRecipient recipient, {required int maxLines}) {
    final icon = switch (recipient) {
      ContactRecipient() || NewContactRecipient() => Icons.person,
      PeerRecipient() => Icons.devices,
    };
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          // A contact can bear the same name, and only a library is notified.
          semanticLabel: recipient is PeerRecipient
              ? TranslationService.translate(context, 'library')
              : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            recipient.displayName,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _knownField() {
    return DropdownButtonFormField<LoanRecipient>(
      key: _knownFieldKey,
      isExpanded: true,
      // Let menu entries grow to two lines; the closed field stays
      // on a single line through selectedItemBuilder below.
      itemHeight: null,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: TranslationService.translate(context, 'filter_borrowers'),
      ),
      selectedItemBuilder: (context) => _recipients
          .map((recipient) => _recipientRow(recipient, maxLines: 1))
          .toList(),
      items: _recipients.map((recipient) {
        return DropdownMenuItem<LoanRecipient>(
          value: recipient,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _recipientRow(recipient, maxLines: 2),
          ),
        );
      }).toList(),
      onChanged: _onKnownChanged,
    );
  }

  Widget _nameField() {
    return TextField(
      controller: _nameController,
      maxLength: _personNameMaxLength,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        counterText: '',
        labelText: TranslationService.translate(
          context,
          _recipients.isEmpty ? 'loan_person_name' : 'loan_or_type_name',
        ),
      ),
      onChanged: _onNameChanged,
      onSubmitted: (_) => _confirm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookTitle = widget.bookTitle;
    return AlertDialog(
      title: Text(TranslationService.translate(context, 'lend_book_title')),
      // The keyboard of the name field takes half of a phone.
      scrollable: true,
      content: _isLoading
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (bookTitle != null) ...[
                    Text(
                      bookTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_recipients.isNotEmpty) ...[
                    Text(
                      TranslationService.translate(
                        context,
                        'select_contact_lend',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _knownField(),
                    const SizedBox(height: 16),
                  ],
                  _nameField(),
                  if (_typedNameIsKnown)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          TranslationService.translate(
                            context,
                            'loan_person_known',
                          ),
                        ),
                      ),
                    ),
                  for (final recipient in _proposals)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: _recipientRow(recipient, maxLines: 2),
                      onTap: () =>
                          _knownFieldKey.currentState?.didChange(recipient),
                    ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(TranslationService.translate(context, 'cancel')),
        ),
        ElevatedButton(
          onPressed: _choice == null ? null : _confirm,
          child: Text(TranslationService.translate(context, 'lend_btn')),
        ),
      ],
    );
  }
}
