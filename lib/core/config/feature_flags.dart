class FeatureFlags {
  const FeatureFlags._();

  static const bool enableBetaModules = bool.fromEnvironment(
    'ENABLE_BETA_MODULES',
    defaultValue: false,
  );
}
