import 'package:flutter/material.dart';
import '../models/policy_model.dart';
import '../widgets/receipt_table_widget.dart';
import '../widgets/receipt_mobile_card.dart';
import '../widgets/receipt_detail_bottom_sheet.dart';

class PolicyReviewScreen extends StatefulWidget {
  const PolicyReviewScreen({super.key});

  @override
  State<PolicyReviewScreen> createState() => _PolicyReviewScreenState();
}

class _PolicyReviewScreenState extends State<PolicyReviewScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PolicyData policyData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSamplePolicy();
  }

  void _loadSamplePolicy() {
    policyData = PolicyData(
      polizaId: '91807X03',
      titular: 'YOLANDA MAGDALENA TAVARES BERNAL',
      asegurados: [
        'YOLANDA MAGDALENA TAVARES BERNAL',
        'YOLANDA RUIBAL TAVARES',
        'ENRIQUE RUIBAL TAVARES',
      ],
      formaPago: 'Mensual',
      fechaCorte: '31/10/2026',
      inicioVigencia: '05/06/2026',
      finVigencia: '05/06/2027',
      recibos: List.generate(12, (index) {
        final num = index + 1;
        final isPaid = num <= 5;
        // Monthly periods starting 05/06/2026 (DateTime rolls months over the year end).
        final from = DateTime(2026, 6 + index, 5);
        final to = DateTime(2026, 7 + index, 5);
        final paidOn = DateTime(2026, 7 + index, 1);
        String dmy(DateTime d) =>
            '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
        return ReceiptItem(
          reciboNumber: num,
          vigenciaDel: dmy(from),
          vigenciaAl: dmy(to),
          importe: num == 1 ? 14133.23 : 11987.24,
          estatus: isPaid ? PaymentStatus.pagado : PaymentStatus.porVencer,
          fechaPago: isPaid ? dmy(paidOn) : null,
          diasAntesFinPeriodo: isPaid ? to.difference(paidOn).inDays : null,
          formaPago: isPaid ? '03 Transferencia electrónica' : null,
          uuidComplemento: isPaid ? '04AE8BCD-76B2-11F1-B07E-C9EFFB8$num' : null,
          folioComplemento: isPaid ? 'GMI 04071908${num}C' : null,
        );
      }),
    );
  }

  void _openReceipt(ReceiptItem receipt) {
    showReceiptDetailSheet(
      context,
      receipt,
      policy: policyData,
      onPaymentRegistered: (_) {}, // TODO: hook up payment registration
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisión de Póliza'),
        backgroundColor: const Color(0xFF1B365D),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Exportar Póliza',
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.table_chart), text: 'Tabla Completa'),
            Tab(icon: Icon(Icons.view_agenda), text: 'Tarjetas Móvil'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSummaryHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ReceiptTableWidget(
                    recibos: policyData.recibos,
                    onReceiptTap: _openReceipt,
                  ),
                ),
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: policyData.recibos.length,
                  itemBuilder: (context, index) {
                    final r = policyData.recibos[index];
                    return ReceiptMobileCard(
                      receipt: r,
                      onTap: () => _openReceipt(r),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Póliza: ${policyData.polizaId}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B365D)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  policyData.formaPago,
                  style: const TextStyle(color: Color(0xFF0369A1), fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Titular: ${policyData.titular}', style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: policyData.porcentajeAvance,
            backgroundColor: const Color(0xFFE2E8F0),
            color: const Color(0xFF10B981),
            minHeight: 6,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${policyData.recibosConPagoCount} de ${policyData.recibos.length} recibos pagados', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              Text('${(policyData.porcentajeAvance * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
            ],
          ),
        ],
      ),
    );
  }
}
