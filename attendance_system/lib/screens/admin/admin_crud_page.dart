
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../services/admin_service.dart';
import '../shared/ams_screen.dart';

class AdminField {
  final String keyName, label;
  final bool numeric, required;
  final String? optionsEndpoint, optionLabel, optionValue;
  final String? optionFilterKey;
  final int? optionFilterValue;

  const AdminField(
      this.keyName,
      this.label, {
        this.numeric = false,
        this.required = true,
        this.optionsEndpoint,
        this.optionLabel,
        this.optionValue,
        this.optionFilterKey,
        this.optionFilterValue,
      });

  bool get isDropdown => optionsEndpoint != null;
}

class AdminCrudPage extends StatefulWidget {
  final String title, endpoint;
  final IconData icon;
  final String idKey, titleKey, subtitleKey;
  final List<AdminField> fields;

  const AdminCrudPage({
    super.key,
    required this.title,
    required this.endpoint,
    required this.icon,
    required this.idKey,
    required this.titleKey,
    required this.subtitleKey,
    required this.fields,
  });

  @override
  State<AdminCrudPage> createState() => _AdminCrudPageState();
}

class _AdminCrudPageState extends State<AdminCrudPage> {
  final AdminService _api = AdminService();

  final TextEditingController _search = TextEditingController();

  late Future<List<Map<String, dynamic>>> _future;
  late Future<void> _lookupsFuture;

  final Map<String, List<Map<String, dynamic>>> _options = {};

  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _future = _api.list(widget.endpoint);
    _lookupsFuture = _loadLookups();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Load dropdown data used by Add/Edit forms.
  Future<void> _loadLookups() async {
    final endpoints = widget.fields
        .where((field) => field.isDropdown)
        .map((field) => field.optionsEndpoint!)
        .toSet();

    for (final endpoint in endpoints) {
      try {
        _options[endpoint] = await _api.list(endpoint);
      } catch (_) {
        _options[endpoint] = [];
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _reload() {
    if (!mounted) return;

    setState(() {
      _future = _api.list(widget.endpoint);
    });
  }

  Future<void> _refresh() async {
    _reload();

    try {
      await _future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  String _value(Map<String, dynamic> row, String key) {
    return (row[key] ?? '').toString();
  }

  String _labelFor(AdminField field, dynamic value) {
    final rows = _options[field.optionsEndpoint] ?? [];

    for (final row in rows) {
      if ('${row[field.optionValue]}' == '$value') {
        final label = '${row[field.optionLabel] ?? value}';

        if (field.optionsEndpoint == '/users/') {
          return '$label • ${row['email'] ?? ''}';
        }

        if (field.optionsEndpoint == '/teachers/') {
          return '${row['fname'] ?? ''} '
              '${row['lname'] ?? ''} • '
              '${row['employee_id'] ?? ''}';
        }

        return label;
      }
    }

    return value?.toString() ?? '';
  }

  List<Map<String, dynamic>> _filtered(
      List<Map<String, dynamic>> rows,
      ) {
    final query = _search.text.trim().toLowerCase();

    if (query.isEmpty) return rows;

    return rows.where((row) {
      return row.values.any(
            (value) => value.toString().toLowerCase().contains(query),
      );
    }).toList();
  }

  // ADD / EDIT
  Future<void> _form({Map<String, dynamic>? row}) async {
    if (_busy) return;

    final editing = row != null;

    // Ensure dropdown data is loaded before opening the form.
    await _lookupsFuture;

    if (!mounted) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AdminCrudFormDialog(
        title: widget.title,
        fields: widget.fields,
        options: _options,
        initialRow: row,
        editing: editing,
        labelFor: _labelFor,
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _busy = true);

    try {
      if (editing) {
        await _api.update(
          widget.endpoint,
          '${row[widget.idKey]}',
          result,
        );
      } else {
        await _api.create(widget.endpoint, result);
      }

      if (!mounted) return;

      _message(
        '${widget.title} ${editing ? 'updated' : 'created'} successfully',
      );

      _reload();
    } catch (error) {
      if (mounted) {
        _message('Save failed: ${_errorText(error)}');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  // DELETE
  Future<void> _delete(Map<String, dynamic> row) async {
    if (_busy) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text(
          'Delete ${_value(row, widget.titleKey)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    setState(() => _busy = true);

    try {
      await _api.delete(
        widget.endpoint,
        '${row[widget.idKey]}',
      );

      if (mounted) {
        _message('Record deleted');
        _reload();
      }
    } catch (error) {
      if (mounted) {
        _message('Delete failed: ${_errorText(error)}');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _errorText(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['detail'] != null) {
        final detail = data['detail'];

        if (detail is List) {
          return detail
              .map((item) =>
          item is Map ? '${item['msg']}' : '$item')
              .join(', ');
        }

        return detail.toString();
      }

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }

      return error.message ?? 'Network request failed';
    }

    return error.toString();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AmsScreen(
      title: widget.title,
      actions: [
        IconButton(
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Add New'),
        backgroundColor: amsBlue,
        foregroundColor: Colors.white,
      ),
      child: Column(
        children: [
          if (_busy)
            const LinearProgressIndicator(minHeight: 2),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:
                'Search ${widget.title.toLowerCase()}...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // RECORD LIST
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 42,
                            color: Colors.redAccent,
                          ),
                          const Text('Could not load records'),
                          Text(
                            _errorText(snapshot.error!),
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _reload,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final rows = _filtered(snapshot.data ?? []);

                if (rows.isEmpty) {
                  return const AmsEmptyState(
                    title: 'No records found',
                    message:
                    'Add a record or change your search.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      16, 8, 16, 90,
                    ),
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final record = rows[index];
                      final id = record[widget.idKey];

                      final subtitle = widget.fields
                          .where((field) => field.isDropdown)
                          .map(
                            (field) =>
                        '${field.label}: '
                            '${_labelFor(field, record[field.keyName])}',
                      )
                          .toList();

                      if (subtitle.isEmpty) {
                        subtitle.add(
                          '${widget.subtitleKey}: '
                              '${_value(record, widget.subtitleKey)}',
                        );
                      }

                      return AmsCard(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                            amsBlue.withOpacity(.1),
                            child: Icon(
                              widget.icon,
                              color: amsBlue,
                            ),
                          ),
                          title: Text(
                            _value(record, widget.titleKey)
                                .isEmpty
                                ? 'Record #$id'
                                : _value(
                              record,
                              widget.titleKey,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: amsNavy,
                            ),
                          ),
                          subtitle: Text(
                            '${subtitle.join('\n')}\n'
                                'Record ID: $id',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,

                          // EDIT / DELETE MENU
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _form(row: record);
                              }

                              if (value == 'delete') {
                                _delete(record);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                    ),
                                    SizedBox(width: 10),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 10),
                                    Text('Delete'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: null,
    );
  }
}

// ---------------------------------------------------------
// ADD / EDIT DIALOG
// Controllers are owned and disposed by this StatefulWidget.
// This prevents premature disposal during dialog animations.
// ---------------------------------------------------------

class _AdminCrudFormDialog extends StatefulWidget {
  final String title;
  final List<AdminField> fields;
  final Map<String, List<Map<String, dynamic>>> options;
  final Map<String, dynamic>? initialRow;
  final bool editing;

  final String Function(AdminField, dynamic) labelFor;

  const _AdminCrudFormDialog({
    required this.title,
    required this.fields,
    required this.options,
    required this.initialRow,
    required this.editing,
    required this.labelFor,
  });

  @override
  State<_AdminCrudFormDialog> createState() =>
      _AdminCrudFormDialogState();
}

class _AdminCrudFormDialogState
    extends State<_AdminCrudFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _selected = {};

  @override
  void initState() {
    super.initState();

    for (final field in widget.fields) {
      final initialValue =
      widget.initialRow?[field.keyName];

      if (field.isDropdown) {
        final options =
            widget.options[field.optionsEndpoint] ?? [];

        // Match by string so integer and string IDs work.
        for (final option in options) {
          if ('${option[field.optionValue]}' ==
              '$initialValue') {
            _selected[field.keyName] =
            option[field.optionValue];
            break;
          }
        }
      } else {
        _controllers[field.keyName] =
            TextEditingController(
              text: initialValue?.toString() ?? '',
            );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  List<Map<String, dynamic>> _fieldOptions(
      AdminField field,
      ) {
    final options =
        widget.options[field.optionsEndpoint] ?? [];

    return options.where((option) {
      if (field.optionFilterKey == null) return true;

      return '${option[field.optionFilterKey]}' ==
          '${field.optionFilterValue}';
    }).toList();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final output = <String, dynamic>{};

    // Add selected dropdown values.
    for (final field in widget.fields) {
      if (!field.isDropdown) continue;

      final value = _selected[field.keyName];

      if (value != null) {
        output[field.keyName] = value;
      }
    }

    // Add text field values.
    for (final field in widget.fields) {
      if (field.isDropdown) continue;

      final value =
      _controllers[field.keyName]!.text.trim();

      if (value.isNotEmpty) {
        output[field.keyName] = field.numeric
            ? int.tryParse(value) ?? value
            : value;
      }
    }

    Navigator.of(context).pop(output);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        '${widget.editing ? 'Edit' : 'Add'} '
            '${widget.title.replaceFirst(RegExp(r's$'), '')}',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.fields.map((field) {
                final decoration = InputDecoration(
                  labelText: field.label,
                  filled: true,
                  fillColor: amsBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                );

                // DROPDOWN FIELD
                if (field.isDropdown) {
                  final options = _fieldOptions(field);

                  final selectedValue =
                  _selected[field.keyName];

                  final valid = options.any(
                        (option) =>
                    '${option[field.optionValue]}' ==
                        '$selectedValue',
                  );

                  return Padding(
                    padding:
                    const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<dynamic>(
                      value: valid ? selectedValue : null,
                      decoration: decoration,
                      isExpanded: true,
                      items: options.map((option) {
                        final value =
                        option[field.optionValue];

                        return DropdownMenuItem<dynamic>(
                          value: value,
                          child: Text(
                            widget.labelFor(field, value),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selected[field.keyName] = value;
                        });
                      },
                      validator: (value) {
                        if (field.required && value == null) {
                          return '${field.label} is required';
                        }

                        return null;
                      },
                    ),
                  );
                }

                // TEXT FIELD
                return Padding(
                  padding:
                  const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller:
                    _controllers[field.keyName],
                    keyboardType: field.numeric
                        ? TextInputType.number
                        : TextInputType.text,
                    decoration: decoration,
                    validator: (value) {
                      if (field.required &&
                          (value == null ||
                              value.trim().isEmpty)) {
                        return '${field.label} is required';
                      }

                      return null;
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            widget.editing ? 'Update' : 'Save',
          ),
        ),
      ],
    );
  }
}
