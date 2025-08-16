import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class CustomDropdownNew<T> extends StatelessWidget {
  final String label;
  final String hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final DropdownMenuItem<T> Function(BuildContext, T) itemBuilder;
  final bool isEnabled;

  CustomDropdownNew({
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.itemBuilder,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          decoration: BoxDecoration(
            color: isEnabled ? whiteColor : Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              hint: Text(
                hintText,
                style: secondaryTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: regular,
                ),
              ),
              items: items.map((item) {
                return itemBuilder(context, item);
              }).toList(),
              onChanged: isEnabled ? onChanged : null, // Disable interaction
              style: blackTextStyle.copyWith(
                fontSize: 14,
                fontWeight: regular,
              ),
              dropdownColor: whiteColor,
            ),
          ),
        ),
      ],
    );
  }
}

class CustomDropdownSearch<T> extends StatefulWidget {
  final String label;
  final String hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final DropdownMenuItem<T> Function(BuildContext, T) itemBuilder;
  final String Function(T item) searchField;
  final bool isEnabled;

  const CustomDropdownSearch({
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.itemBuilder,
    required this.searchField,
    this.isEnabled = true,
    Key? key,
  }) : super(key: key);

  @override
  _CustomDropdownSearchState<T> createState() =>
      _CustomDropdownSearchState<T>();
}

class _CustomDropdownSearchState<T> extends State<CustomDropdownSearch<T>> {
  late List<T> filteredItems;
  final TextEditingController searchController = TextEditingController();
  T? selectedValue;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    selectedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant CustomDropdownSearch<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      filteredItems = widget.items;
    }
    if (widget.value != oldWidget.value) {
      selectedValue = widget.value;
    }
  }

  void _filterItems(String query) {
    setState(() {
      filteredItems = widget.items
          .where((item) => widget
              .searchField(item)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();

      // Reset the dropdown value when searching
      selectedValue = null;
      if (widget.onChanged != null) {
        widget.onChanged!(null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: widget.isEnabled ? whiteColor : secondaryColor,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              // Search TextField
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Cari...',
                  border: InputBorder.none,
                ),
                onChanged: _filterItems,
              ),
              const SizedBox(height: 8),
              // Dropdown Button
              DropdownButtonHideUnderline(
                child: DropdownButton<T>(
                  value: selectedValue,
                  isExpanded: true,
                  hint: Text(widget.hintText),
                  items: filteredItems.map((item) {
                    return widget.itemBuilder(context, item);
                  }).toList(),
                  onChanged: widget.isEnabled
                      ? (value) {
                          setState(() {
                            selectedValue = value;
                            if (widget.onChanged != null) {
                              widget.onChanged!(value);
                            }
                          });
                        }
                      : null,
                  menuMaxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomDropdownButton2<T> extends StatefulWidget {
  final String label;
  final String hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final DropdownMenuItem<T> Function(BuildContext, T) itemBuilder;
  final String Function(T item) searchField;
  final bool isEnabled;

  const CustomDropdownButton2({
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.itemBuilder,
    required this.searchField,
    this.isEnabled = true,
    Key? key,
  }) : super(key: key);

  @override
  _CustomDropdownButton2State<T> createState() =>
      _CustomDropdownButton2State<T>();
}

class _CustomDropdownButton2State<T> extends State<CustomDropdownButton2<T>> {
  late List<T> filteredItems;
  final TextEditingController searchController = TextEditingController();
  T? selectedValue;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    selectedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant CustomDropdownButton2<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      filteredItems = widget.items;
    }
    if (widget.value != oldWidget.value) {
      selectedValue = widget.value;
    }
  }

  void _filterItems(String query) {
    setState(() {
      filteredItems = widget.items
          .where((item) => widget
              .searchField(item)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonHideUnderline(
          child: DropdownButton2<T>(
            value: selectedValue,
            isExpanded: true,
            hint: Text(
              widget.hintText,
              style: secondaryTextStyle.copyWith(
                fontSize: 14,
                fontWeight: regular,
              ),
            ),
            items: filteredItems.map((item) {
              return widget.itemBuilder(context, item);
            }).toList(),
            onChanged: widget.isEnabled
                ? (T? value) {
                    setState(() {
                      selectedValue = value;
                      if (widget.onChanged != null) {
                        widget.onChanged!(value);
                      }
                    });
                  }
                : null,
            buttonStyleData: ButtonStyleData(
              decoration: BoxDecoration(
                color: whiteColor,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            dropdownStyleData: const DropdownStyleData(
              maxHeight: 350,
            ),
            menuItemStyleData: const MenuItemStyleData(
              height: 40,
            ),
            dropdownSearchData: DropdownSearchData(
              searchController: searchController,
              searchInnerWidgetHeight: 50,
              searchInnerWidget: Container(
                height: 50,
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 4,
                  right: 8,
                  left: 8,
                ),
                child: TextFormField(
                  expands: true,
                  maxLines: null,
                  controller: searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    hintText: 'Cari ${widget.label}...',
                    hintStyle: blackTextStyle.copyWith(
                      fontSize: 12,
                      fontWeight: regular,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              searchMatchFn: (DropdownMenuItem<T> item, String searchValue) {
                // Ensure that item.value is not null
                if (item.value == null) {
                  return false; // Return false if the item is null
                }

                // Use the search field function on the actual value of the item
                final field =
                    widget.searchField(item.value!); // Use the non-null value

                // Perform the search match
                return field.toLowerCase().contains(searchValue.toLowerCase());
              },
            ),
            onMenuStateChange: (isOpen) {
              if (!isOpen) {
                searchController.clear();
              }
            },
          ),
        ),
      ],
    );
  }
}
