import 'package:flutter/material.dart';

/// Zoekveld boven een lijst, met een knop om leeg te maken. Herbruikbaar:
/// wandelingen, rankings en groepen gebruiken het met hun eigen label.
class SearchFieldWidget extends StatefulWidget {
  const SearchFieldWidget({
    super.key,
    required this.label,
    required this.onChanged,
  });

  /// Wat je kan zoeken, bv. 'Zoeken op spelersnaam'.
  final String label;

  /// De nieuwe zoektekst, bij elke letter.
  final ValueChanged<String> onChanged;

  @override
  State<SearchFieldWidget> createState() => _SearchFieldWidgetState();
}

class _SearchFieldWidgetState extends State<SearchFieldWidget> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Zoektekst wissen',
                icon: const Icon(Icons.clear),
                onPressed: _clear,
              ),
      ),
      onChanged: (text) {
        widget.onChanged(text);
        setState(() {});
      },
    );
  }
}
