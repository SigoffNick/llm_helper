import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DebugVarsReaderWidget extends StatefulWidget {
  const DebugVarsReaderWidget({
    super.key,
    required this.jsonData,
    this.initiallyExpanded = false,
    this.typesShown = false,
    this.rootLabel = 'Variables',
    this.keyStyle = const TextStyle(
      color: Color(0xFF9876AA),
      fontWeight: FontWeight.w600,
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.stringStyle = const TextStyle(
      color: Color(0xFF6A8759),
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.numberStyle = const TextStyle(
      color: Color(0xFF6897BB),
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.boolStyle = const TextStyle(
      color: Color(0xFFCC7832),
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.nullStyle = const TextStyle(
      color: Color(0xFF808080),
      fontFamily: 'monospace',
      fontSize: 13,
      fontStyle: FontStyle.italic,
    ),
    this.summaryStyle = const TextStyle(
      color: Color(0xFFB6B6B6),
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.typeStyle = const TextStyle(
      color: Color(0xFF7A7E85),
      fontFamily: 'monospace',
      fontSize: 12,
    ),
    this.punctuationStyle = const TextStyle(
      color: Color(0xFFB6B6B6),
      fontFamily: 'monospace',
      fontSize: 13,
    ),
    this.backgroundColor = const Color(0xFF2B2B2B),
    this.selectionColor = const Color(0x33214683),
    this.guideColor = const Color(0xFF3C3F41),
  });

  final dynamic jsonData;
  final bool initiallyExpanded;
  final bool typesShown;
  final String rootLabel;
  final TextStyle keyStyle;
  final TextStyle stringStyle;
  final TextStyle numberStyle;
  final TextStyle boolStyle;
  final TextStyle nullStyle;
  final TextStyle summaryStyle;
  final TextStyle typeStyle;
  final TextStyle punctuationStyle;
  final Color backgroundColor;
  final Color selectionColor;
  final Color guideColor;

  @override
  State<DebugVarsReaderWidget> createState() => _DebugVarsReaderWidgetState();
}

class _DebugVarsReaderWidgetState extends State<DebugVarsReaderWidget> {
  final Map<String, bool> _expandedState = <String, bool>{};
  final Map<String, bool> _selectedState = <String, bool>{};

  @override
  void initState() {
    super.initState();
    _resetState();
  }

  @override
  void didUpdateWidget(covariant DebugVarsReaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jsonData != widget.jsonData ||
        oldWidget.initiallyExpanded != widget.initiallyExpanded ||
        oldWidget.rootLabel != widget.rootLabel) {
      _resetState();
    }
  }

  void _resetState() {
    _expandedState
      ..clear()
      ..['root'] = widget.initiallyExpanded;
    _selectedState
      ..clear()
      ..['root'] = false;
    _initializeStates(widget.jsonData, 'root');
  }

  void _initializeStates(dynamic data, String path) {
    if (data is Map) {
      _expandedState[path] ??= widget.initiallyExpanded;
      _selectedState[path] ??= false;
      data.forEach((dynamic key, dynamic value) {
        _initializeStates(value, '$path/$key');
      });
      return;
    }

    if (data is List) {
      _expandedState[path] ??= widget.initiallyExpanded;
      _selectedState[path] ??= false;
      for (var index = 0; index < data.length; index++) {
        _initializeStates(data[index], '$path/$index');
      }
      return;
    }

    _selectedState[path] ??= false;
  }

  void _setExpandedForAll(bool expanded) {
    setState(() {
      for (final path in _expandedState.keys) {
        _expandedState[path] = expanded;
      }
    });
  }

  void _toggleExpanded(String path) {
    setState(() {
      _expandedState[path] = !(_expandedState[path] ?? false);
    });
  }

  void _toggleSelection(String path) {
    setState(() {
      _selectedState[path] = !(_selectedState[path] ?? false);
    });
  }

  Future<void> _copyToClipboard(dynamic value) async {
    final text = switch (value) {
      Map() || List() => const JsonEncoder.withIndent('  ').convert(value),
      String() => value,
      null => 'null',
      _ => value.toString(),
    };

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${text.length} characters'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildJsonTree(dynamic data, String path, String key) {
    if (data is Map) {
      return _buildCollectionNode(
        data: data,
        path: path,
        key: key,
        countLabel: '${data.length} entr${data.length == 1 ? 'y' : 'ies'}',
        bracketPreview: '{}',
      );
    }

    if (data is List) {
      return _buildCollectionNode(
        data: data,
        path: path,
        key: key,
        countLabel: '${data.length} item${data.length == 1 ? '' : 's'}',
        bracketPreview: '[]',
      );
    }

    return _buildLeafNode(value: data, path: path, key: key);
  }

  Widget _buildCollectionNode({
    required dynamic data,
    required String path,
    required String key,
    required String countLabel,
    required String bracketPreview,
  }) {
    final isExpanded = _expandedState[path] ?? false;
    final entries = data is Map
        ? data.entries
            .map(
              (MapEntry<dynamic, dynamic> entry) => _buildJsonTree(
                entry.value,
                '$path/${entry.key}',
                entry.key.toString(),
              ),
            )
            .toList()
        : List<Widget>.generate(
            (data as List).length,
            (int index) => _buildJsonTree(data[index], '$path/$index', '[$index]'),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          key: ValueKey<String>('toggle:$path'),
          onTap: () => _toggleExpanded(path),
          onLongPress: () => _copyToClipboard(data),
          child: Container(
            color:
                _selectedState[path] == true ? widget.selectionColor : Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: <Widget>[
                Icon(
                  isExpanded ? Icons.expand_more : Icons.chevron_right,
                  size: 18,
                  color: widget.summaryStyle.color,
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(text: key, style: widget.keyStyle),
                        TextSpan(text: ': ', style: widget.punctuationStyle),
                        TextSpan(
                          text: '$bracketPreview $countLabel',
                          style: widget.summaryStyle,
                        ),
                        if (widget.typesShown)
                          TextSpan(
                            text: '  ${data.runtimeType}',
                            style: widget.typeStyle,
                          ),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Container(
            margin: const EdgeInsets.only(left: 9),
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: widget.guideColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entries,
            ),
          ),
      ],
    );
  }

  Widget _buildLeafNode({
    required dynamic value,
    required String path,
    required String key,
  }) {
    return InkWell(
      key: ValueKey<String>('leaf:$path'),
      onTap: () => _toggleSelection(path),
      onLongPress: () => _copyToClipboard(value),
      child: Container(
        color:
            _selectedState[path] == true ? widget.selectionColor : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 18,
              child: Icon(
                Icons.circle,
                size: 6,
                color: widget.guideColor,
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: key, style: widget.keyStyle),
                    TextSpan(text: ': ', style: widget.punctuationStyle),
                    TextSpan(
                      text: _formatValue(value),
                      style: _styleForValue(value),
                    ),
                    if (widget.typesShown)
                      TextSpan(
                        text: '  ${value?.runtimeType ?? 'null'}',
                        style: widget.typeStyle,
                      ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatValue(dynamic value) {
    if (value == null) {
      return 'null';
    }
    if (value is String) {
      return '"$value"';
    }
    return value.toString();
  }

  TextStyle _styleForValue(dynamic value) {
    if (value == null) {
      return widget.nullStyle;
    }
    if (value is String) {
      return widget.stringStyle;
    }
    if (value is num) {
      return widget.numberStyle;
    }
    if (value is bool) {
      return widget.boolStyle;
    }
    return widget.summaryStyle;
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.guideColor),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  widget.rootLabel,
                  style: widget.summaryStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _setExpandedForAll(true),
                  icon: const Icon(Icons.unfold_more, size: 16),
                  label: const Text('Expand all'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _setExpandedForAll(false),
                  icon: const Icon(Icons.unfold_less, size: 16),
                  label: const Text('Collapse all'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildJsonTree(widget.jsonData, 'root', widget.rootLabel),
          ],
        ),
      ),
    );
  }
}
