import 'package:flutter/material.dart';

class StyleText {
  // Heading Styles
  static TextStyle heading1(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.headlineLarge!.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
      fontSize: 32,
    );
  }

  static TextStyle heading2(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
      fontSize: 28,
    );
  }

  static TextStyle heading3(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.headlineSmall!.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
      fontSize: 24,
    );
  }

  static TextStyle heading4(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
      fontSize: 20,
    );
  }

  // Body Styles
  static TextStyle bodyLarge(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodyLarge!.copyWith(
      color: color,
      fontSize: 18,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle bodyMedium(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: color,
      fontSize: 16,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle bodySmall(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
      color: color,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle bodyExtraSmall(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
      color: color,
      fontSize: 12,
      fontWeight: FontWeight.w400,
    );
  }

  // Label/Caption Styles
  static TextStyle labelLarge(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
      color: color,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle labelMedium(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelMedium!.copyWith(
      color: color,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle labelSmall(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelSmall!.copyWith(
      color: color,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
  }

  // Button Styles
  static TextStyle buttonLarge(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
      color: color,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    );
  }

  static TextStyle buttonMedium(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
      color: color,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    );
  }

  static TextStyle buttonSmall(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
      color: color,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    );
  }

  // App-specific text styles
  static TextStyle cardTitle(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
      color: color,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle cardSubtitle(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: color,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle statNumber(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
      color: color,
      fontSize: 32,
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle statLabel(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
      color: color,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    );
  }
}
