import 'package:material_ui/material_ui.dart';

/// Reusable case-insensitive substring search input (research.md #6),
/// consumed by [ContactListsScreen], [ContactListAddMembersScreen], and
/// `ContactsScreen`. Purely presentational — filtering itself happens in
/// the owning controller/screen against an already-loaded in-memory list.
class SearchBox extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  const SearchBox({
    super.key,
    this.hintText = 'Search',
    required this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        key: const ValueKey('search-box'),
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          isDense: true,
        ),
      ),
    );
  }
}
