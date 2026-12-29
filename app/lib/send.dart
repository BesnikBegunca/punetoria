import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'theme.dart';

enum Channel { whatsapp, sms }

/// Hap WhatsApp-in ose Mesazhet me porosinë të shkruar. Blerësi e dërgon vetë.
Uri orderUri(Channel c, Shop shop, Order order) {
  final text = Uri.encodeComponent(order.message);
  return Uri.parse(switch (c) {
    Channel.whatsapp => 'https://wa.me/${shop.digits}?text=$text',
    Channel.sms => 'sms:+${shop.digits}&body=$text',
  });
}

Future<bool> sendOrder(BuildContext context, Channel c, Shop shop, Order order) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(orderUri(c, shop, order), mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('Mesazhi nuk u hap: $e');
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(
      backgroundColor: ink,
      content: Text('Nuk u hap. Provo mënyrën tjetër të dërgimit.', style: type(15, color: Colors.white)),
    ));
  }
  return opened;
}
