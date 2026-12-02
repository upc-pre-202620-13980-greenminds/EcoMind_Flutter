/// Public sandbox identifiers. Secret provider keys belong only in the backend.
class PaymentPublicConfig {
  static const culqiPublicKey = String.fromEnvironment(
    'CULQI_PUBLIC_KEY',
    defaultValue: 'pk_test_Z2WRdxu0EQOGU2Ge',
  );

  static const paypalClientId = String.fromEnvironment(
    'PAYPAL_CLIENT_ID',
    defaultValue: 'AUmHZeDzviWVJj_rnXU_c5wEhRKANH7yy_HFdJVDWxgsc1lX_8xYrfG0NJqLJHynBKAsXy4YsaIzZeh2',
  );
}
