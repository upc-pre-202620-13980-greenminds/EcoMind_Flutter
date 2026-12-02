import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:ecomind_parents/l10n/app_localizations.dart';

class EventLocationMap extends StatefulWidget {
  const EventLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.enabled,
    required this.onSelected,
  });

  final String latitude;
  final String longitude;
  final bool enabled;
  final void Function(double latitude, double longitude) onSelected;

  @override
  State<EventLocationMap> createState() => _EventLocationMapState();
}

class _EventLocationMapState extends State<EventLocationMap> {
  WebViewController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null ||
        kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    final error = AppLocalizations.of(context).eventMapError;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFEEEEEE))
      ..addJavaScriptChannel(
        'EventLocation',
        onMessageReceived: (message) {
          if (!mounted) return;
          if (message.message == 'ready') {
            setState(() {
              _ready = true;
              _failed = false;
            });
            _sync();
            return;
          }
          if (!widget.enabled) return;
          try {
            final point = jsonDecode(message.message) as List;
            final lat = (point[0] as num).toDouble();
            final lng = (point[1] as num).toDouble();
            if (lat.isFinite &&
                lng.isFinite &&
                lat.abs() <= 90 &&
                lng.abs() <= 180) {
              widget.onSelected(lat, lng);
            }
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              request.url == 'about:blank' ||
                  request.url.startsWith('data:text/html')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onWebResourceError: (error) {
            if (mounted && error.isForMainFrame == true) {
              setState(() => _failed = true);
            }
          },
        ),
      )
      ..loadHtmlString(_html(error));
  }

  @override
  void didUpdateWidget(covariant EventLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  Future<void> _sync() async {
    if (!_ready) return;
    final lat = double.tryParse(widget.latitude.replaceAll(',', '.'));
    final lng = double.tryParse(widget.longitude.replaceAll(',', '.'));
    final valid =
        lat != null &&
        lng != null &&
        lat.isFinite &&
        lng.isFinite &&
        lat.abs() <= 90 &&
        lng.abs() <= 180;
    try {
      await _controller?.runJavaScript(
        'window.setEnabled(${widget.enabled});'
        '${valid ? 'window.setPoint($lat,$lng);' : ''}',
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  String _html(String error) =>
      '''<!DOCTYPE html>
<html><head><meta name="viewport" content="width=device-width,initial-scale=1.0">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
 integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="">
<style>html,body,#map{margin:0;width:100%;height:100%;overflow:hidden}
#error{position:absolute;z-index:1000;top:4px;left:42px;right:4px;background:white;font:11px sans-serif;padding:4px}
.leaflet-control-attribution{font-size:9px}</style></head>
<body><div id="map"></div><div id="error"></div>
<script>document.getElementById('error').textContent=${jsonEncode(error).replaceAll('<', r'\u003c')};</script>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
 integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
<script>
if(window.L){
 const error=document.getElementById('error'); error.style.display='none';
 const map=L.map('map').setView([-12.0464,-77.0428],13);
 const tiles=L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png',{
 maxZoom:19,attribution:'&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'}).addTo(map);
 tiles.on('tileerror',()=>error.style.display='block');
 tiles.on('tileload',()=>error.style.display='none');
 let marker=null,enabled=true;
 function place(lat,lng){const p=L.latLng(lat,lng);
 if(marker){marker.setLatLng(p);}else{
 marker=L.marker(p,{draggable:enabled}).addTo(map);
 marker.on('dragend',()=>{const p=marker.getLatLng().wrap();place(p.lat,p.lng);
 if(enabled)EventLocation.postMessage(JSON.stringify([p.lat,p.lng]));});}}
 window.setPoint=(lat,lng)=>{place(lat,lng);if(!map.getBounds().contains([lat,lng]))map.panTo([lat,lng]);};
 window.setEnabled=(value)=>{enabled=value;if(marker){value?marker.dragging.enable():marker.dragging.disable();}};
 map.on('click',e=>{if(!enabled)return;const p=e.latlng.wrap();if(Math.abs(p.lat)>90)return;
 place(p.lat,p.lng);EventLocation.postMessage(JSON.stringify([p.lat,p.lng]));});
 new ResizeObserver(()=>map.invalidateSize()).observe(document.getElementById('map'));
 requestAnimationFrame(()=>map.invalidateSize());EventLocation.postMessage('ready');
}
</script></body></html>''';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_controller == null || _failed) {
      return ColoredBox(
        color: const Color(0xFFEEEEEE),
        child: Center(
          child: Text(l10n.eventMapError, textAlign: TextAlign.center),
        ),
      );
    }
    return IgnorePointer(
      ignoring: !widget.enabled,
      child: WebViewWidget(
        controller: _controller!,
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
        },
      ),
    );
  }
}
