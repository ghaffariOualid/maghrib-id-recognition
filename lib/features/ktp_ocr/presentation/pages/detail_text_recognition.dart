import 'package:flutter/material.dart';
import 'package:flutter_firebase_ml_kit/core/constant/constant_helper.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/data/models/ktp_data_model.dart';

class DetailTextRecognition extends StatelessWidget {
  final KtpDataModel _ktpDataModel;
  const DetailTextRecognition({Key? key, required KtpDataModel ktpDataModel})
      : _ktpDataModel = ktpDataModel,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    // Moroccan ID specific controllers
    TextEditingController nomController = TextEditingController();
    TextEditingController prenomController = TextEditingController();
    TextEditingController dateNaissanceController = TextEditingController();
    TextEditingController cinController = TextEditingController();

    // Keep existing controllers for compatibility
    TextEditingController nikController = TextEditingController();
    TextEditingController namaLengkapController = TextEditingController();
    TextEditingController tempatLahirController = TextEditingController();
    TextEditingController tanggalLahirController = TextEditingController();
    TextEditingController jenisKelaminController = TextEditingController();
    TextEditingController golDarahController = TextEditingController();
    TextEditingController alamatFullController = TextEditingController();
    TextEditingController alamatController = TextEditingController();
    TextEditingController rtrwController = TextEditingController();
    TextEditingController kelDesaController = TextEditingController();
    TextEditingController kecamatanController = TextEditingController();
    TextEditingController agamaController = TextEditingController();
    TextEditingController statusPerkawinanController = TextEditingController();
    TextEditingController pekerjaanController = TextEditingController();
    TextEditingController kewarganegaraanController = TextEditingController();
    TextEditingController berlakuHinggaController = TextEditingController();

    void modelToTextEditing() {
      // Populate Moroccan ID specific fields
      nomController.text = _ktpDataModel.nom ?? "";
      prenomController.text = _ktpDataModel.prenom ?? "";
      dateNaissanceController.text = _ktpDataModel.dateNaissance ?? "";
      cinController.text = _ktpDataModel.cin ?? "";

      // Populate existing fields for compatibility
      nikController.text = _ktpDataModel.nik ?? "";
      namaLengkapController.text = _ktpDataModel.namaLengkap ?? "";
      tempatLahirController.text = _ktpDataModel.tempatLahir ?? "";
      tanggalLahirController.text = _ktpDataModel.tanggalLahir ?? "";
      jenisKelaminController.text = _ktpDataModel.jenisKelamin ?? "";
      golDarahController.text = _ktpDataModel.golDarah ?? "";
      alamatFullController.text = _ktpDataModel.alamatFull ?? "";
      alamatController.text = _ktpDataModel.alamat ?? "";
      rtrwController.text = _ktpDataModel.rtrw ?? "";
      kelDesaController.text = _ktpDataModel.kelDesa ?? "";
      kecamatanController.text = _ktpDataModel.kecamatan ?? "";
      agamaController.text = _ktpDataModel.agama ?? "";
      statusPerkawinanController.text = _ktpDataModel.statusPerkawinan ?? "";
      pekerjaanController.text = _ktpDataModel.pekerjaan ?? "";
      kewarganegaraanController.text = _ktpDataModel.kewarganegaraan ?? "";
      berlakuHinggaController.text = _ktpDataModel.berlakuHingga ?? "";
    }

    modelToTextEditing();

    Widget inputText(TextEditingController controller, String label, {IconData? icon}) {
      return Container(
        margin: const EdgeInsets.only(top: 45),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: greyColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Row(
                  children: [
                    Icon(
                      icon ?? Icons.person_pin,
                      color: primaryColor,
                      size: 25,
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    Expanded(
                        child: TextFormField(
                      onChanged: (value) {},
                      controller: controller,
                      style: TextStyle(color: blackColor),
                      decoration: InputDecoration.collapsed(
                          hintText: label,
                          hintStyle: TextStyle(color: darkGreyColor)),
                    ))
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Text Recognition"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              height: MediaQuery.of(context).size.height,
              child: ListView(
                children: [
                  // Moroccan ID Card Section
                  Container(
                    margin: const EdgeInsets.only(top: 20, bottom: 10),
                    child: Text(
                      "Moroccan National ID Card",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  inputText(nomController, "Nom (Last Name)", icon: Icons.person),
                  inputText(prenomController, "Prénom (First Name)", icon: Icons.person_outline),
                  inputText(dateNaissanceController, "Date de naissance (Date of Birth)", icon: Icons.calendar_today),
                  inputText(cinController, "CIN (National ID Number)", icon: Icons.credit_card),

                  // Divider
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 20),
                    child: Divider(color: primaryColor.withOpacity(0.3)),
                  ),

                  // Additional Fields Section
               
               
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
