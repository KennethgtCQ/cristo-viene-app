import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';

Color colorPanelDesplegable(Brightness brightness) =>
    brightness == Brightness.dark ? const Color(0xFF1C1C1C) : Colors.white;

class AppDropdownFormField<T> extends FormField<T> {
  AppDropdownFormField({
    super.key,
    required this.items,
    required this.onChanged,
    super.initialValue,
    this.decoration = const InputDecoration(),
    this.hint,
  }) : super(
         enabled: onChanged != null && items.isNotEmpty,
         builder: (field) => AppDropdown<T>(
           items: items,
           value: field.value,
           decoration: decoration.copyWith(errorText: field.errorText),
           hint: hint,
           onChanged: onChanged == null
               ? null
               : (value) {
                   field.didChange(value);
                   onChanged(value);
                 },
         ),
       );

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;
  final Widget? hint;
}

class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.decoration = const InputDecoration(),
    this.hint,
    this.trigger,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;
  final Widget? hint;
  final Widget? trigger;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  final _focus = FocusNode();
  double? _width;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final enabled = widget.items.isNotEmpty && widget.onChanged != null;
    final selected = widget.items
        .where((item) => item.value == widget.value)
        .firstOrNull;
    final optionShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    final width = _width;
    return MenuAnchor(
      childFocusNode: _focus,
      alignmentOffset: const Offset(0, 12),
      consumeOutsideTap: true,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          colorPanelDesplegable(theme.brightness),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Color(0x8C000000)),
        elevation: const WidgetStatePropertyAll(12),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
        minimumSize: WidgetStatePropertyAll(Size(width ?? 0, 0)),
        maximumSize: WidgetStatePropertyAll(Size(width ?? 320, 280)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radio),
          ),
        ),
      ),
      menuChildren: [
        for (final item in widget.items)
          Builder(
            builder: (context) {
              final isSelected = identical(item, selected);
              return MenuItemButton(
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(Size(0, 50)),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 16),
                  ),
                  shape: WidgetStatePropertyAll(optionShape),
                  textStyle: WidgetStatePropertyAll(
                    theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.disabled)
                        ? theme.disabledColor
                        : isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (isSelected) {
                      return dark
                          ? const Color(0xFF2B2B2B)
                          : const Color(0xFFF0F0F0);
                    }
                    if (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused)) {
                      return dark
                          ? const Color(0xFF242424)
                          : const Color(0xFFF7F7F7);
                    }
                    return Colors.transparent;
                  }),
                ),
                onPressed: enabled && item.enabled
                    ? () {
                        item.onTap?.call();
                        widget.onChanged!(item.value);
                      }
                    : null,
                child: Semantics(selected: isSelected, child: item.child),
              );
            },
          ),
      ],
      builder: (context, controller, _) => Semantics(
        expanded: enabled ? controller.isOpen : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: _focus,
            borderRadius: BorderRadius.circular(AppSizes.radio),
            onTap: !enabled
                ? null
                : () {
                    if (controller.isOpen) {
                      controller.close();
                    } else {
                      if (widget.trigger == null) {
                        final ancho = context.size?.width;
                        if (ancho != _width) setState(() => _width = ancho);
                      }
                      controller.open();
                    }
                  },
            child:
                widget.trigger ??
                InputDecorator(
                  isEmpty: selected == null && widget.hint == null,
                  isFocused: controller.isOpen,
                  decoration: widget.decoration.copyWith(enabled: enabled),
                  child: Row(
                    children: [
                      Expanded(
                        child: DefaultTextStyle(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: enabled
                                ? (selected == null
                                      ? theme.hintColor
                                      : theme.colorScheme.onSurface)
                                : theme.disabledColor,
                          ),
                          child:
                              selected?.child ??
                              widget.hint ??
                              const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        controller.isOpen
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: 20,
                        color: enabled ? theme.hintColor : theme.disabledColor,
                      ),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
