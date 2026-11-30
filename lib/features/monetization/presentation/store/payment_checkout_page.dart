import 'dart:convert';

import 'package:ecomind_parents/features/monetization/domain/store_catalog.dart';
import 'package:ecomind_parents/features/monetization/infrastructure/payment_public_config.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentToken {
  final String method;
  final String token;
  final String email;
  const PaymentToken(this.method, this.token, this.email);
}

class PaymentCheckoutView extends StatefulWidget {
  final GemPackage package;
  final String provider;
  final ValueChanged<PaymentToken> onToken;
  final VoidCallback onError;
  const PaymentCheckoutView({
    super.key,
    required this.package,
    required this.provider,
    required this.onToken,
    required this.onError,
  });

  @override
  State<PaymentCheckoutView> createState() => _PaymentCheckoutViewState();
}

class _PaymentCheckoutViewState extends State<PaymentCheckoutView> {
  static const _culqiKey = PaymentPublicConfig.culqiPublicKey;
  static const _paypalId = PaymentPublicConfig.paypalClientId;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri?.scheme != 'ecomind-payment') {
              return NavigationDecision.navigate;
            }
            if (uri?.host == 'success') {
              final method = uri!.queryParameters['method'] ?? '';
              final token = uri.queryParameters['token'] ?? '';
              final email = uri.queryParameters['email'] ?? '';
              if (token.isNotEmpty && mounted) {
                widget.onToken(PaymentToken(method, token, email));
              }
            } else if (uri?.host == 'error' && mounted) {
              widget.onError();
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadHtmlString(
        widget.provider == 'CULQI' ? _culqiHtml() : _paypalHtml(),
        baseUrl: 'https://checkout.ecomind.test',
      );
  }

  String _culqiHtml() {
    final amount = (widget.package.price * 100).round();
    final key = jsonEncode(_culqiKey);
    final currency = jsonEncode(widget.package.currency);
    return '''<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1">
<script src="https://checkout.culqi.com/js/v4"></script></head><body>
<p>Completa el pago en Culqi con datos de prueba.</p><button onclick="openCulqi()">Abrir Culqi</button>
<script>
function openCulqi() {
  if (!window.Culqi) { location.href='ecomind-payment://error'; return; }
  Culqi.publicKey=$key;
  Culqi.settings({title:'EcoMind',currency:$currency,amount:$amount});
  Culqi.options({lang:'es',installments:false,paymentMethods:{tarjeta:true,yape:true,bancaMovil:false,agente:false,billetera:false,cuotealo:false}});
  Culqi.open();
}
function culqi() {
  if (Culqi.token) {
    const token=Culqi.token.id;
    const method=token.startsWith('ype_')?'YAPE':'CARD';
    const email=Culqi.token.email||'';
    location.href='ecomind-payment://success?method='+method+'&token='+encodeURIComponent(token)+'&email='+encodeURIComponent(email);
  } else if (Culqi.error) { location.href='ecomind-payment://error'; }
}
window.onload=openCulqi;
</script></body></html>''';
  }

  String _paypalHtml() {
    final clientId = Uri.encodeQueryComponent(_paypalId);
    final isPen = widget.package.currency.toUpperCase() == 'PEN';
    final amount = (isPen ? widget.package.price * 0.27 : widget.package.price)
        .toStringAsFixed(2);
    final currency = isPen ? 'USD' : widget.package.currency.toUpperCase();
    return '''<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1">
<script src="https://www.paypal.com/sdk/js?client-id=$clientId&currency=$currency&disable-funding=card"></script></head><body>
<p>Completa el pago con PayPal Sandbox. Total: $currency $amount.</p><div id="paypal-button-container"></div>
<script>
paypal.Buttons({
  createOrder: (data, actions) => actions.order.create({purchase_units:[{amount:{value:'$amount'}}]}),
  onApprove: (data) => {
    location.href='ecomind-payment://success?method=PAYPAL&token='+encodeURIComponent(data.orderID)+'&email=';
  },
  onError: () => { location.href='ecomind-payment://error'; }
}).render('#paypal-button-container');
</script></body></html>''';
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
