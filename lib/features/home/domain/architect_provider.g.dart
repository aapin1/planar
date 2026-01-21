// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'architect_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$architectHash() => r'79c21344872607be8803650e0e0fbe57fa56886c';

/// Provider that manages the Planar AI Architect conversation flow
/// Handles the "Interrogation Loop" and "Secrets Wizard" features
///
/// Copied from [Architect].
@ProviderFor(Architect)
final architectProvider =
    AutoDisposeNotifierProvider<Architect, ConversationState>.internal(
  Architect.new,
  name: r'architectProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$architectHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Architect = AutoDisposeNotifier<ConversationState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
