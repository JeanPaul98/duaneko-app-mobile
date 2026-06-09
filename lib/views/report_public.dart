import 'dart:convert';
import 'dart:io';
import 'package:duaneko_2/views/actu/actu_screen.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:quickalert/quickalert.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decode/jwt_decode.dart';

import '../constants/constants.dart';
import '../constants/endpoints.dart';

class ReportPublic extends StatefulWidget {
  // final myToken;
  const ReportPublic({super.key});

  @override
  State<ReportPublic> createState() => _ReportPublicState();
}

// enum Wilds { wild_dumps, clogged_gutters }

class _ReportPublicState extends State<ReportPublic> {
  final picker = ImagePicker();
  String imagebase64 = "";
  File? _image;
  Position? _currentPosition;
  String _currentAddress = '';
  final _formKey = GlobalKey<FormState>();
  final ScrollController _firstController = ScrollController();
  final TextEditingController _descriptionController = TextEditingController();
  TextEditingController typeController = TextEditingController();
  String? wild = "depots sauvages";
  bool isAnonyme = true;

  String? filename;
  String description = "";
  double latitude = 0.0;
  double longitude = 0.0;
  SharedPreferences? sharedPreferences;
  String token = '';
  String? user_id;

  Future<void> _permission() async {
    LocationPermission permission;
    permission = await Geolocator.requestPermission();
  }

  void _getCurrentLocation() {
    _permission();
    Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.best,
            forceAndroidLocationManager: true)
        .then((Position position) {
      setState(() {
        _currentPosition = position;
        _getAddressFromLatLng();
      });
    }).catchError((e) {
      print(e);
    });
  }

  Future<void> _getAddressFromLatLng() async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          _currentPosition!.latitude, _currentPosition!.longitude);

      Placemark place = placemarks[0];

      setState(() {
        _currentAddress =
            "${place.locality}, ${place.postalCode}, ${place.country}";
      });
    } catch (e) {
      print(e);
    }
  }

  //Image Picker function to get image from gallery
  // Future getImageFromGallery() async {
  //   final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  //   setState(() {
  //     if (pickedFile != null) {
  //       _image = File(pickedFile.path);
  //     }
  //   });
  //   if (_image != null) {
  //     Uint8List imagebytes = await _image!.readAsBytes();
  //     String base64string =
  //         base64.encode(imagebytes); //convert bytes to base64 string
  //     setState(() {
  //       imagebase64 = base64string;
  //     });
  //   }
  //   Navigator.pop(context);
  // }

  //Image Picker function to get image from camera
  Future getImageFromCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
    if (_image != null) {
      Uint8List imagebytes = await _image!.readAsBytes();
      String base64string =
          base64.encode(imagebytes); //convert bytes to base64 string
      setState(() {
        imagebase64 = base64string;
      });
    }
    Navigator.pop(context);
  }

  void showAlert() {
    QuickAlert.show(
      title: "Signalement",
      context: context,
      type: QuickAlertType.success,
      text: 'Signalement fait avec success!',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  void clean() {
    setState(() {
      _descriptionController.clear();
      _image = null;
      wild = "";
    });
  }

  Future<void> storeData() async {
    final dio = Dio();
    _getCurrentLocation();
    String filename = _image!.path.split('/').last;
    FormData formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(_image!.path, filename: filename),
      'description': _descriptionController.text,
      'type': wild,
      'latitude': _currentPosition?.latitude,
      'longitude': _currentPosition?.longitude,
      'status': 'en cours',
      // 'userId': null
    });

    Response response = await dio.post(
        "${Endpoints.baseUrl}/auth/reports/public",
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}));
    clean();
    showAlert();

    print(response);
  }

  Future<void> storeDataVisible() async {
    final dio = Dio();
    _getCurrentLocation();
    Map<String, dynamic> jwtDecodeToken = Jwt.parseJwt(token);
    user_id = jwtDecodeToken['sub'];

    String filename = _image!.path.split('/').last;
    FormData formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(_image!.path, filename: filename),
      'description': _descriptionController.text,
      'type': wild,
      'latitude': _currentPosition?.latitude,
      'longitude': _currentPosition?.longitude,
      'status': 'pending',
      'user_id': user_id
    });
    dio.options.headers["Authorization"] = "Bearer $token";

    Response response = await dio.post(
        "${Endpoints.baseUrl}/auth/reports/$user_id",
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}));

    clean();
    showAlert();

    print(response);
  }

  void getUserConnect() async {
    final dio = Dio();

    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      Response response = await dio.get(
        "${Endpoints.baseUrl}/auth/me",
      );
      print(response.statusCode);
    } on DioException catch (e) {
      print('Erreur:${e.response!.data}');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      sharedPreferences = await SharedPreferences.getInstance();
      token = sharedPreferences!.getString('access_token')!;
      getUserConnect();
    });

    _getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: Container(),
          title: const Text(
            "Je signale un dépotoire",
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Form(
                key: _formKey,
                child: Column(children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 220,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              image: _image == null
                                  ? const AssetImage(
                                      'assets/images/emptyimage.png')
                                  : FileImage(_image!) as ImageProvider,
                              fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                          right: 20,
                          bottom: -24,
                          child: SizedBox(
                            height: 50,
                            width: 50,
                            child: RawMaterialButton(
                              fillColor: kPrimaryLightColor,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              onPressed: () {
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text(
                                          'Veuillez Prendre Une Photo',
                                          style: GoogleFonts.roboto(
                                              color: Colors.black,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w400),
                                        ),
                                        content: SingleChildScrollView(
                                          child: ListBody(children: [
                                            InkWell(
                                              onTap: () {
                                                getImageFromCamera();
                                              },
                                              splashColor: Colors.greenAccent,
                                              child: Row(
                                                children: [
                                                  const Padding(
                                                    padding: EdgeInsets.all(8),
                                                    child: Icon(
                                                      Icons.camera,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                  Text('Camera',
                                                      style: GoogleFonts.roboto(
                                                          color: Colors.black,
                                                          fontSize: 20,
                                                          fontWeight:
                                                              FontWeight.w400)),
                                                ],
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                Navigator.pop(context);
                                              },
                                              splashColor: Colors.greenAccent,
                                              child: Row(
                                                children: [
                                                  const Padding(
                                                    padding: EdgeInsets.all(8),
                                                    child: Icon(
                                                      Icons.remove_circle,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                  Text('Annuler',
                                                      style: GoogleFonts.roboto(
                                                          color: Colors.red,
                                                          fontSize: 20,
                                                          fontWeight:
                                                              FontWeight.w400)),
                                                ],
                                              ),
                                            ),
                                          ]),
                                        ),
                                      );
                                    });
                              },
                              child: const Icon(
                                Icons.add_a_photo_outlined,
                              ),
                            ),
                          ))
                    ],
                  ),
                  ListView(
                    shrinkWrap: true,
                    controller: _firstController,
                    children: [
                      Column(
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          Text('Type de signalisation',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400)),
                          const SizedBox(
                            height: 15,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: const Color(0xFFD3E8D2),
                                    ),
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(7)),
                                height: 155,
                                width: 130,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text('Dépots sauvages',
                                          style: GoogleFonts.roboto(
                                              color: Colors.black,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Image.asset(
                                      'assets/images/ds.png',
                                      height: 65,
                                      width: 68,
                                      fit: BoxFit.cover,
                                    ),
                                    Radio(
                                        value: "depots sauvages",
                                        groupValue: wild,
                                        onChanged: (value) {
                                          print(value);
                                          setState(() {
                                            wild = value.toString();
                                          });
                                        }),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                width: 15,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: const Color(0xFFD3E8D2),
                                    ),
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(7)),
                                height: 155,
                                width: 130,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text('Cannivaux bouchés',
                                          style: GoogleFonts.roboto(
                                              color: Colors.black,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Image.asset(
                                      'assets/images/cannivaux.png',
                                      height: 65,
                                      width: 68,
                                      fit: BoxFit.cover,
                                    ),
                                    Radio(
                                        value: "cannivaux bouches",
                                        groupValue: wild,
                                        onChanged: (value) {
                                          setState(() {
                                            wild = value.toString();
                                            print(wild);
                                          });
                                        }),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          Text('Description',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400)),
                          Padding(
                            padding: const EdgeInsets.all(13.0),
                            child: TextFormField(
                              keyboardType: TextInputType.multiline,
                              maxLines: 5,
                              controller: _descriptionController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'le champ ne doit pas etre vide';
                                }

                                return null;
                              },
                              onChanged: (value) => description = value,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      width: 1, color: Color(0xFFD3E8D2)),
                                ),
                                hintText: 'Décrivez le dépotoire?',
                                labelText: 'Description *',
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Text('Visibilté du signal',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400)),
                          const SizedBox(
                            height: 10,
                          ),
                          Container(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    print('visible');
                                    setState(() {
                                      isAnonyme = !isAnonyme;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                        color: isAnonyme
                                            ? kPrimaryColor
                                            : kPrimaryLightColor,
                                        borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(15),
                                            bottomLeft: Radius.circular(15))),
                                    child: Text(
                                      'Visible',
                                      style: GoogleFonts.roboto(
                                          color: isAnonyme
                                              ? Colors.white
                                              : const Color(0xFF78829D),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    print('anonyme');

                                    setState(() {
                                      isAnonyme = !isAnonyme;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                        color: isAnonyme
                                            ? kPrimaryLightColor
                                            : kPrimaryColor,
                                        borderRadius: const BorderRadius.only(
                                            topRight: Radius.circular(15),
                                            bottomRight: Radius.circular(15))),
                                    child: Text(
                                      'Anonyme',
                                      style: GoogleFonts.roboto(
                                          color: isAnonyme
                                              ? const Color(0xFF78829D)
                                              : Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          _image == null
                              ? Container()
                              : ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      if (isAnonyme) {
                                        storeDataVisible();
                                      } else {
                                        storeData();
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF006D33),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14.0)),
                                    minimumSize: const Size(180, 40),
                                  ),
                                  child: Text(
                                    'Signaler',
                                    style: GoogleFonts.roboto(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                        ],
                      ),
                    ],
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
