import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AdvertiseTab extends StatefulWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;

  const AdvertiseTab({
    super.key,
    required this.data,
    required this.token,
    required this.onRefresh,
  });

  @override
  State<AdvertiseTab> createState() => _AdvertiseTabState();
}

class _AdvertiseTabState extends State<AdvertiseTab> {
  String adType = 'click';
  String? imageBase64;
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final urlCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final budgetCtrl = TextEditingController();
  final durationCtrl = TextEditingController(text: '30');

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => imageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}');
  }

  Future<void> submit() async {
    if (imageBase64 == null) { _toast('تصویر را انتخاب کنید'); return; }
    if (titleCtrl.text.trim().isEmpty) { _toast('عنوان را وارد کنید'); return; }
    if (descCtrl.text.trim().isEmpty) { _toast('توضیحات را وارد کنید'); return; }

    Map<String, dynamic> r;
    if (adType == 'click') {
      r = await ApiService.call('createAd', [
        widget.token,
        {
          'title': titleCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'image': imageBase64,
          'adUrl': urlCtrl.text.trim(),
          'clickPrice': int.tryParse(priceCtrl.text) ?? 0,
          'budget': int.tryParse(budgetCtrl.text) ?? 0,
        }
      ]);
    } else {
      r = await ApiService.call('createRewardedAd', [
        widget.token,
        {
          'title': titleCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'image': imageBase64,
          'adUrl': urlCtrl.text.trim(),
          'reward': int.tryParse(priceCtrl.text) ?? 0,
          'duration': int.tryParse(durationCtrl.text) ?? 30,
          'budget': int.tryParse(budgetCtrl.text) ?? 0,
        }
      ]);
    }

    _toast(r['message'] ?? '');
    if (r['success'] == true) {
      titleCtrl.clear();
      descCtrl.clear();
      urlCtrl.clear();
      priceCtrl.clear();
      budgetCtrl.clear();
      setState(() => imageBase64 = null);
      widget.onRefresh();
    }
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'ثبت تبلیغ جدید',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _typeBtn('کلیکی', 'click')),
            const SizedBox(width: 8),
            Expanded(child: _typeBtn('ادیوری', 'rewarded')),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: pickImage,
          child: Text(
            imageBase64 == null ? 'انتخاب تصویر' : '✓ تصویر انتخاب شد',
          ),
        ),
        _field('عنوان', titleCtrl),
        _field('توضیحات', descCtrl, maxLines: 3),
        _field('لینک مقصد (اختیاری)', urlCtrl),
        _field(
          adType == 'click'
              ? 'پاداش هر کلیک (تومان)'
              : 'پاداش تماشا (حداقل ۵۰۰)',
          priceCtrl,
          number: true,
        ),
        if (adType == 'rewarded')
          _field('مدت زمان (ثانیه، ۵ تا ۱۲۰)', durationCtrl, number: true),
        _field('تعداد نمایش', budgetCtrl, number: true),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7c3aed),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text(
            'ارسال برای بررسی',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _typeBtn(String label, String val) {
    final active = adType == val;
    return GestureDetector(
      onTap: () => setState(() => adType = val),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF7c3aed) : const Color(0xFF141a2e),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : Colors.white60,
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    int maxLines = 1,
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label,
          filled: true,
          fillColor: const Color(0xFF1c2238),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}