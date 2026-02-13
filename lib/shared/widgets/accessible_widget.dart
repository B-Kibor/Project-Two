import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accessibility/accessibility_provider.dart';
import '../accessibility/tts_service.dart';
import '../localization/localization_service.dart';

class AccessibleWidget extends ConsumerWidget {
  final Widget child;
  final String? semanticLabel;
  final String? ttsText;
  final VoidCallback? onTap;
  final bool isButton;
  final bool isDanger;

  const AccessibleWidget({
    super.key,
    required this.child,
    this.semanticLabel,
    this.ttsText,
    this.onTap,
    this.isButton = false,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessibility = ref.watch(accessibilityProvider);
    final localization = ref.watch(localizationProvider);
    final tts = ref.read(ttsProvider.notifier);

    return Directionality(
      textDirection: localization.isRTL() ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaleFactor: accessibility.effectiveTextScale,
        ),
        child: Semantics(
          label: semanticLabel,
          button: isButton,
          onTap: () {
            if (accessibility.readAloud && ttsText != null) {
              tts.speak(ttsText!);
            }
            onTap?.call();
          },
          child: Container(
            constraints: BoxConstraints(
              minHeight: accessibility.minTapTarget,
              minWidth: accessibility.minTapTarget,
            ),
            child: Padding(
              padding: EdgeInsets.all(accessibility.contentPadding / 2),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class AccessibleButton extends ConsumerWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? ttsText;
  final bool isDanger;
  final bool isPrimary;

  const AccessibleButton({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticLabel,
    this.ttsText,
    this.isDanger = false,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessibility = ref.watch(accessibilityProvider);
    final theme = Theme.of(context);
    final tts = ref.read(ttsProvider.notifier);

    return AccessibleWidget(
      semanticLabel: semanticLabel,
      ttsText: ttsText,
      isButton: true,
      isDanger: isDanger,
      child: ElevatedButton(
        onPressed: onPressed == null ? null : () {
          if (accessibility.readAloud && ttsText != null) {
            tts.speak(ttsText!);
          }
          onPressed?.call();
        },
        style: ElevatedButton.styleFrom(
          minimumSize: Size(accessibility.minTapTarget * 2, accessibility.minTapTarget),
          padding: EdgeInsets.all(accessibility.contentPadding),
          backgroundColor: isDanger 
              ? theme.colorScheme.error
              : isPrimary 
                  ? theme.colorScheme.primary
                  : null,
          foregroundColor: isDanger 
              ? theme.colorScheme.onError
              : isPrimary 
                  ? theme.colorScheme.onPrimary
                  : null,
        ),
        child: child,
      ),
    );
  }
}

class AccessibleCard extends ConsumerWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? ttsText;
  final bool isDanger;

  const AccessibleCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.ttsText,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessibility = ref.watch(accessibilityProvider);
    final theme = Theme.of(context);
    final tts = ref.read(ttsProvider.notifier);

    Color? cardColor;
    if (isDanger) {
      cardColor = accessibility.highContrast 
          ? theme.colorScheme.error.withOpacity(0.8)
          : theme.colorScheme.errorContainer.withOpacity(0.3);
    }

    return AccessibleWidget(
      semanticLabel: semanticLabel,
      ttsText: ttsText,
      isButton: onTap != null,
      isDanger: isDanger,
      child: Card(
        color: cardColor,
        child: InkWell(
          onTap: onTap == null ? null : () {
            if (accessibility.readAloud && ttsText != null) {
              tts.speak(ttsText!);
            }
            onTap?.call();
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: BoxConstraints(
              minHeight: accessibility.minTapTarget,
            ),
            padding: EdgeInsets.all(accessibility.contentPadding),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Emergency-specific accessible text widget
class EmergencyText extends ConsumerWidget {
  final String text;
  final TextStyle? style;
  final bool isDanger;
  final bool isHeading;

  const EmergencyText(
    this.text, {
    super.key,
    this.style,
    this.isDanger = false,
    this.isHeading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessibility = ref.watch(accessibilityProvider);
    final theme = Theme.of(context);

    TextStyle effectiveStyle = style ?? theme.textTheme.bodyLarge!;
    
    if (isDanger && accessibility.highContrast) {
      effectiveStyle = effectiveStyle.copyWith(
        color: theme.colorScheme.error,
        fontWeight: FontWeight.bold,
      );
    }

    if (isHeading) {
      effectiveStyle = effectiveStyle.copyWith(
        fontSize: (effectiveStyle.fontSize ?? 16) * 1.2,
        fontWeight: FontWeight.bold,
      );
    }

    return AccessibleWidget(
      semanticLabel: isHeading ? 'Heading: $text' : text,
      ttsText: text,
      child: Text(
        text,
        style: effectiveStyle,
      ),
    );
  }
}