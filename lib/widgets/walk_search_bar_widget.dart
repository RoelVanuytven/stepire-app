import 'package:flutter/material.dart';

/// Zoekveld boven de lijst met wandelingen, met een knop om leeg te maken.
class WalkSearchBarWidget extends StatefulWidget {
  const WalkSearchBarWidget({super.key, required this.onChanged});

  /// De nieuwe zoektekst, bij elke letter.
  final ValueChanged<String> onChanged;

  @override
  State<WalkSearchBarWidget> createState() => _WalkSearchBarWidgetState();
}

class _WalkSearchBarWidgetState extends State<WalkSearchBarWidget> {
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
        labelText: 'Zoeken op naam',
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
