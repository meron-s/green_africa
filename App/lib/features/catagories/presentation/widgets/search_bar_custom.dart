import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/search/presentation/screens/search_screen.dart';

class CustomSearchBar extends ConsumerStatefulWidget {
  final EdgeInsetsGeometry margin;
  final String hintText;

  const CustomSearchBar({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.hintText = 'Search farm products...',
  });

  @override
  ConsumerState<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends ConsumerState<CustomSearchBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);

    if (!_focusNode.hasFocus && _controller.text != query) {
      _controller.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }

    return Container(
      margin: widget.margin,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.slate100.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.transparent),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchScreen(initialQuery: _controller.text),
            ),
          );
        },
        child: AbsorbPointer(
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            style: const TextStyle(
              color: AppColors.slate800,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 13, fontWeight: FontWeight.w500),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.slate400, size: 18),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _controller.clear();
                        ref.read(searchQueryProvider.notifier).set('');
                      },
                      icon: const Icon(Icons.close_rounded, color: AppColors.slate400, size: 16),
                      tooltip: 'Clear',
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
    );
  }
}
