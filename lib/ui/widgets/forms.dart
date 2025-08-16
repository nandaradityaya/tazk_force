import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';

class CustomFormField extends StatefulWidget {
  final String title;
  final double maginTextToBox;
  final String? hint;
  final bool obscuretext;
  final bool isShowTitle;
  final bool hasIcon;
  final TextEditingController? controller;

  const CustomFormField({
    super.key,
    required this.title,
    this.maginTextToBox = 8,
    this.hint,
    this.obscuretext = false,
    this.controller,
    this.isShowTitle = true,
    this.hasIcon = false,
  });

  @override
  _CustomFormFieldState createState() => _CustomFormFieldState();
}

class _CustomFormFieldState extends State<CustomFormField> {
  bool isObscure = true;

  @override
  void initState() {
    super.initState();
    isObscure = widget.obscuretext; // inisialisasi berdasarkan parameter
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: widget.maginTextToBox,
        ),
        TextFormField(
          obscureText: isObscure,
          controller: widget.controller,
          decoration: InputDecoration(
            labelText: widget.hint ?? widget.title,
            suffixIcon: widget.hasIcon
                ? IconButton(
                    icon: Icon(
                      isObscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        isObscure = !isObscure; // toggle visibility
                      });
                    },
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class SearchFormField extends StatelessWidget {
  final String title;
  final double maginTextToBox;
  final String? hint;
  final bool obscuretext; // untuk password
  final bool isShowTitle;
  final TextEditingController?
      controller; // controller untuk mengambil value dari textformfield

  const SearchFormField({
    super.key,
    required this.title,
    this.maginTextToBox = 8,
    this.hint,
    this.obscuretext = false, // nilai defaultnya false namun bisa di ubah
    this.controller,
    this.isShowTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // kondisi tampilin label atau tidak
        if (isShowTitle)
          Text(
            title,
            style: blackTextStyle.copyWith(
              fontWeight: medium,
            ),
          ),
        SizedBox(
          height: maginTextToBox,
        ),
        Container(
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          child: TextFormField(
            style: blackTextStyle.copyWith(
              fontSize: 14,
              fontWeight: regular,
            ),
            decoration: InputDecoration.collapsed(
              hintText: hint,
              hintStyle: secondaryTextStyle,
            ),
          ),
        )
      ],
    );
  }
}
