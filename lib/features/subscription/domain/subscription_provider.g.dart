// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$subscriptionHash() => r'ba8539ddcd9b19b7b12c3785a1f65164dc68522f';

/// Provider that manages the user's subscription state
/// Handles checking subscription status and initiating checkout
///
/// Copied from [Subscription].
@ProviderFor(Subscription)
final subscriptionProvider =
    AutoDisposeNotifierProvider<Subscription, SubscriptionState>.internal(
  Subscription.new,
  name: r'subscriptionProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$subscriptionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Subscription = AutoDisposeNotifier<SubscriptionState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
