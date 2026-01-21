// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credits_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$creditsHash() => r'40fc96764e947975442f3c4c82bb47f48e8bfb2a';

/// Provider that manages the user's credit balance
/// Implements the "Pay-As-You-Go" credit system with secure backend sync
///
/// SECURITY: Credits are stored in Firestore and managed by Firebase Functions
/// Local storage is only used as a cache for faster UI updates
///
/// Copied from [Credits].
@ProviderFor(Credits)
final creditsProvider =
    AutoDisposeNotifierProvider<Credits, CreditsState>.internal(
  Credits.new,
  name: r'creditsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$creditsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Credits = AutoDisposeNotifier<CreditsState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
