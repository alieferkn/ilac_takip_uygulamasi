import 'package:flutter/material.dart';
import 'screens/ilac_ekle.dart';
import 'models/ilac.dart';
import 'services/database_helper.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance; // Bildirim servisini başlat
  runApp(IlacTakipApp());
}

class IlacTakipApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Ilac> _ilaclar = [];

  @override
  void initState() {
    super.initState();
    _loadIlaclar();
  }

  Future<void> _loadIlaclar() async {
    final ilaclar = await DatabaseHelper.instance.getIlaclar();
    setState(() {
      _ilaclar = ilaclar;
    });
  }

  Future<void> _deleteIlac(int id) async {
    await DatabaseHelper.instance.deleteIlac(id);
    _loadIlaclar();
  }

  Future<void> _updateKapsulSayisi(Ilac ilac) async {
    if (ilac.kapsulSayisi > 0) {
      ilac.kapsulSayisi -= 1;
      await DatabaseHelper.instance.updateIlac(ilac);
      _loadIlaclar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('İlaç Takip Uygulaması')),
      body: _ilaclar.isEmpty
          ? Center(child: Text('Henüz ilaç eklenmedi'))
          : ListView.builder(
        itemCount: _ilaclar.length,
        itemBuilder: (context, index) {
          final ilac = _ilaclar[index];
          return ListTile(
            title: Text(ilac.ad),
            subtitle: Text(
                'Kapsül: ${ilac.kapsulSayisi} | ${ilac.acTokModu} | Saatler: ${ilac.saatler.join(', ')}'),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () => _deleteIlac(ilac.id!),
            ),
            onTap: () => _updateKapsulSayisi(ilac),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final yeniIlac = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => IlacEkle()),
          );
          if (yeniIlac != null) {
            final ilacId = await DatabaseHelper.instance.insertIlac(yeniIlac);
            // Bildirim zamanla
            for (var saat in yeniIlac.saatler) {
              final now = DateTime.now();
              try {
                final timeParts = saat.split(':');
                if (timeParts.length != 2) {
                  print('Hatalı saat formatı: $saat');
                  continue;
                }
                final scheduledTime = DateTime(
                  now.year,
                  now.month,
                  now.day,
                  int.parse(timeParts[0].trim()),
                  int.parse(timeParts[1].trim()),
                );
                final adjustedTime = scheduledTime.isBefore(now)
                    ? scheduledTime.add(Duration(days: 1))
                    : scheduledTime;
                await NotificationService.instance.scheduleNotification(
                  ilacId * 100 + yeniIlac.saatler.indexOf(saat),
                  yeniIlac.ad,
                  'İlaç vakti! ${yeniIlac.kapsulSayisi} kapsül, ${yeniIlac.acTokModu}.',
                  adjustedTime,
                );
              } catch (e) {
                print('Bildirim zamanlama hatası: $e, saat: $saat');
              }
            }
            _loadIlaclar();
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}