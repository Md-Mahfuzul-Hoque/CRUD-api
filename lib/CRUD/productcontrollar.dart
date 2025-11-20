
import 'dart:convert';

import 'package:crud_api_rest/CRUD/model/productModel.dart';
import 'package:crud_api_rest/CRUD/utils/urls.dart';
import 'package:http/http.dart'as http;

class ProductController{
  List<Data>products = [];
  bool isLoading = true;

  Future fetchProduct() async {
    print('data call');
    final response = await http.get(Uri.parse(Urls.readProduct));

    if(response.statusCode == 200){
      isLoading = false;
      final data = jsonDecode(response.body);

      ProductModel model = ProductModel.fromJson(data);
      products = model.data ?? [];
    }
  }

  Future<bool>createProduct(Data data) async {
    final response = await http.post(
      Uri.parse(Urls.createProduct),
      headers: {
        'Content-Type' : 'application/json'
      },
      body: jsonEncode(
          {
            "ProductName": data.productName,
            "ProductCode": DateTime.now().microsecondsSinceEpoch,
            "Img": data.img,
            "Qty": data.qty,
            "UnitPrice": data.unitPrice,
            "TotalPrice": data.totalPrice,
          }
      ),

    );
    print(response.body);
    print(response.statusCode);
    if(response.statusCode == 200){
      return true;
    }else{
      return false;
    }
  }


  Future<bool> updateProduct(Data data) async {
    if (data.sId == null) return false;

    final response = await http.post(
      Uri.parse(Urls.updateProduct(data.sId!)),
      headers: {
        'Content-Type': 'application/json'
      },
      body: jsonEncode(
          {
            "ProductName": data.productName,
            "ProductCode": data.productCode,
            "Img": data.img,
            "Qty": data.qty,
            "UnitPrice": data.unitPrice,
            "TotalPrice": data.totalPrice,
          }
      ),
    );

    print('Update Response Body: ${response.body}');
    print('Update Status Code: ${response.statusCode}');

    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool>deleteProduct(String ProductId) async {
    final response = await http.get(Uri.parse(Urls.deleteProduct(ProductId)));
    print(response.body);
    if(response.statusCode == 200){
      return true;
    }else{
      return false;
    }
  }
}

