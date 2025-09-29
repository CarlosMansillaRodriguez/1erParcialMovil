// views/historial.dart - CORREGIDO
import 'package:flutter/material.dart';
import 'package:condominnium/services/payment_service.dart';
import 'package:condominnium/services/registersactions.dart';

class HistorialPage extends StatefulWidget {
  const HistorialPage({super.key});

  @override
  State<HistorialPage> createState() => _HistorialPageState();
}

class _HistorialPageState extends State<HistorialPage> {
  final PaymentService _paymentService = PaymentService();
  List<dynamic> facturas = [];
  List<dynamic> pagos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentData();
  }

  Future<void> _loadPaymentData() async {
    try {
      await registrarAccion('Consulta historial', 'Usuario consultó historial de pagos');
      
      final facturasData = await _paymentService.getFacturas();
      final pagosData = await _paymentService.getPagos();

      setState(() {
        facturas = facturasData;
        pagos = pagosData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando historial: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final pagosPagados = pagos.where((pago) => pago['estado'] == 'pagado').toList();
    final facturasPendientes = facturas.where((factura) => factura['estado'] == 'pendiente').toList();

    return RefreshIndicator(
      onRefresh: _loadPaymentData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pagos Realizados
          Card(
            child: ExpansionTile(
              title: Text(
                "Pagos Realizados (${pagosPagados.length})",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              leading: const Icon(Icons.check_circle, color: Colors.green),
              children: pagosPagados.isEmpty
                  ? [
                      const ListTile(
                        title: Text('No hay pagos realizados'),
                        leading: Icon(Icons.info, color: Colors.grey),
                      )
                    ]
                  : pagosPagados.map<Widget>((pago) {
                      return ListTile(
                        leading: const Icon(Icons.payment, color: Colors.green),
                        title: Text(pago['concepto'] ?? 'Pago sin concepto'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Monto: \$${pago['monto'] ?? '0'}'),
                            Text('Fecha: ${_formatDate(pago['fecha_pago'])}'),
                          ],
                        ),
                        trailing: Chip(
                          label: const Text('Pagado'),
                          backgroundColor: Colors.green.shade100,
                        ),
                      );
                    }).toList(),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Facturas Pendientes
          Card(
            child: ExpansionTile(
              title: Text(
                "Facturas Pendientes (${facturasPendientes.length})",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              leading: const Icon(Icons.error, color: Colors.red),
              children: facturasPendientes.isEmpty
                  ? [
                      const ListTile(
                        title: Text('No hay facturas pendientes'),
                        leading: Icon(Icons.info, color: Colors.grey),
                      )
                    ]
                  : facturasPendientes.map<Widget>((factura) {
                      return ListTile(
                        leading: const Icon(Icons.receipt, color: Colors.red),
                        title: Text(factura['concepto'] ?? 'Factura sin concepto'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Monto: \$${factura['monto'] ?? '0'}'),
                            Text('Vencimiento: ${_formatDate(factura['fecha_vencimiento'])}'),
                          ],
                        ),
                        trailing: Chip(
                          label: const Text('Pendiente'),
                          backgroundColor: Colors.red.shade100,
                        ),
                        onTap: () {
                          _showPaymentDialog(factura);
                        },
                      );
                    }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(Map<String, dynamic> factura) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pagar Factura'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Concepto: ${factura['concepto']}'),
              Text('Monto: \$${factura['monto']}'),
              Text('Vencimiento: ${_formatDate(factura['fecha_vencimiento'])}'),
              const SizedBox(height: 10),
              const Text('¿Desea proceder con el pago?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await registrarAccion(
                  'Intento de pago',
                  'Usuario intentó pagar factura: ${factura['concepto']}',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Funcionalidad de pago en desarrollo'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              child: const Text('Pagar'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}