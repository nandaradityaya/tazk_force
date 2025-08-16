import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({
    Key? key,
    required List<String> tabBarItems,
    required List<Widget> tabViewItems,
    Color? selectedCardColor,
    Color? selectedTitleColor,
    Color? unSelectedCardColor,
    Color? unSelectedTitleColor,
    Color? selectedBorderColor,
    Color? unSelectedBorderColor,
    double? selectedTabElevation,
    Duration? duration,
    RoundedRectangleBorder? shape,
    double? tabBarItemExtend,
    EdgeInsets? padding,
    TabBarLocation? tabBarLocation,
    double? tabBarItemHeight,
    double? tabBarItemWidth,
    double? tabViewItemHeight,
    double? tabViewItemWidth,
    TextStyle? titleStyle,
  })  : _selectedCardColor = selectedCardColor,
        _unSelectedCardColor = unSelectedCardColor,
        _selectedTitleColor = selectedTitleColor,
        _unSelectedTitleColor = unSelectedTitleColor,
        _selectedBorderColor = selectedBorderColor,
        _unSelectedBorderColor = unSelectedBorderColor,
        _tabBarItems = tabBarItems,
        _tabViewItems = tabViewItems,
        _duration = duration,
        _shape = shape,
        _tabBarItemExtend = tabBarItemExtend,
        _padding = padding,
        _tabBarLocation = tabBarLocation,
        _selectedTabElevation = selectedTabElevation,
        _tabBarItemHeight = tabBarItemHeight,
        _tabBarItemWidth = tabBarItemWidth,
        _tabViewItemHeight = tabViewItemHeight,
        _tabViewItemWidth = tabViewItemWidth,
        _titleStyle = titleStyle,
        super(key: key);

  final Color? _selectedCardColor;
  final Color? _unSelectedCardColor;
  final Color? _selectedTitleColor;
  final Color? _unSelectedTitleColor;
  final Color? _selectedBorderColor;
  final Color? _unSelectedBorderColor;

  final double? _selectedTabElevation;
  final double? _tabBarItemHeight;
  final double? _tabBarItemWidth;
  final double? _tabViewItemHeight;
  final double? _tabViewItemWidth;
  final TextStyle? _titleStyle;

  final List<String> _tabBarItems;
  final List<Widget> _tabViewItems;
  final Duration? _duration;
  final RoundedRectangleBorder? _shape;
  final double? _tabBarItemExtend;
  final EdgeInsets? _padding;
  final TabBarLocation? _tabBarLocation;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

enum TabBarLocation {
  top,
  bottom,
}

class _CustomTabBarState extends State<CustomTabBar> {
  int _selectedIndex = 0;
  late final PageController _pageController;

  void _changeSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.animateToPage(_selectedIndex,
          duration: widget._duration ?? const Duration(milliseconds: 200),
          curve: Curves.ease);
    });
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        widget._tabBarLocation == TabBarLocation.top ||
                widget._tabBarLocation == null
            ? _TabBarItems(context)
            : const SizedBox.shrink(),
        _TabViewItems(),
        widget._tabBarLocation == TabBarLocation.bottom
            ? _TabBarItems(context)
            : const SizedBox.shrink(),
      ],
    );
  }

  // ignore: non_constant_identifier_names
  SizedBox _TabViewItems() {
    return SizedBox(
      height:
          widget._tabViewItemHeight ?? MediaQuery.of(context).size.height * 0.8,
      width: widget._tabViewItemWidth ?? MediaQuery.of(context).size.width,
      child: Container(
        margin: const EdgeInsets.only(
          top: defaultMargin,
          left: defaultMargin,
          right: defaultMargin,
        ),
        child: PageView(
          controller: _pageController,
          onPageChanged: (value) => _changeSelectedIndex(value),
          children: widget._tabViewItems,
        ),
      ),
    );
  }

  // ignore: non_constant_identifier_names
  Padding _TabBarItems(BuildContext context) {
    return Padding(
      padding: widget._padding ??
          EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height * 0.01,
          ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment
            .spaceAround, // Mengatur elemen dengan jarak merata
        children: widget._tabBarItems.asMap().entries.map((entry) {
          int index = entry.key;
          String tabItem = entry.value;
          return GestureDetector(
            onTap: () => setState(() {
              _changeSelectedIndex(index);
            }),
            child: Container(
              width: widget._tabBarItemWidth ??
                  MediaQuery.of(context).size.width /
                      widget._tabBarItems.length,
              height: widget._tabBarItemHeight ??
                  MediaQuery.of(context).size.height * 0.07,
              decoration: BoxDecoration(
                color: _selectedIndex == index
                    ? widget._selectedCardColor ??
                        _CustomTabBarColor().selectedCardColor
                    : widget._unSelectedCardColor ??
                        _CustomTabBarColor().unSelectedCardColor,
                border: Border.all(
                  color: _selectedIndex == index
                      ? widget._selectedBorderColor ??
                          _CustomTabBarColor().selectedBorderColor
                      : widget._unSelectedBorderColor ??
                          _CustomTabBarColor().unSelectedBorderColor,
                ),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: Text(
                  tabItem,
                  textAlign: TextAlign.center,
                  style: widget._titleStyle ??
                      Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: _selectedIndex == index
                              ? widget._selectedTitleColor ??
                                  _CustomTabBarColor().selectedTitleColor
                              : widget._unSelectedTitleColor ??
                                  _CustomTabBarColor().unSelectedTitleColor),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CustomTabBarColor {
  final Color unSelectedCardColor = whiteColor;
  final Color selectedCardColor = lightPrimary;
  final Color selectedTitleColor = primaryColor;
  final Color unSelectedTitleColor = secondaryColor;
  final Color selectedBorderColor = lightPrimary;
  final Color unSelectedBorderColor = secondaryColor;
}
