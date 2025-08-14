import 'package:flutter/material.dart';
import '../models/ilac.dart';

class IlacEkle extends StatefulWidget {
  @override
  _IlacEkleState createState() => _IlacEkleState();
}

class _IlacEkleState extends State<IlacEkle> {
  final _formKey = GlobalKey<FormState>();
  String _ad = '';
  int _kapsulSayisi = 0;
  String _acTokModu = 'Aç';
  List<String> _saatler = [];

  void _saatEkle() async {
    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selectedTime != null) {
      setState(() {
        // Saat formatını HH:mm olarak garanti et
        final hour = selectedTime.hour.toString().padLeft(2, '0');
        final minute = selectedTime.minute.toString().padLeft(2, '0');
        _saatler.add('$hour:$minute');
      });
    }
  }

  void _kaydet() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Ilac yeniIlac = Ilac(
        ad: _ad,
        kapsulSayisi: _kapsulSayisi,
        acTokModu: _acTokModu,
        saatler: _saatler,
      );
      Navigator.pop(context, yeniIlac);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('İlaç Ekle')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'İlaç Adı'),
                validator: (value) =>
                value!.isEmpty ? 'İlaç adı giriniz' : null,
                onSaved: (value) => _ad = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Kapsül Sayısı'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                value!.isEmpty ? 'Kapsül sayısı giriniz' : null,
                onSaved: (value) => _kapsulSayisi = int.parse(value!),
              ),
              DropdownButtonFormField<String>(
                value: _acTokModu,
                items: ['Aç', 'Tok'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _acTokModu = value!),
                decoration: InputDecoration(labelText: 'Aç/Tok Modu'),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _saatEkle,
                child: Text('Saat Ekle'),
              ),
              Wrap(
                children: _saatler
                    .map((saat) => Chip(
                  label: Text(saat),
                  onDeleted: () => setState(() => _saatler.remove(saat)),
                ))
                    .toList(),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _kaydet,
                child: Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}