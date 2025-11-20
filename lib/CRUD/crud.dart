import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:crud_api_rest/CRUD/model/productModel.dart';
import 'package:crud_api_rest/CRUD/productcontrollar.dart';
import 'package:http/http.dart' as http;

class CRUD extends StatefulWidget {
  const CRUD({super.key});

  @override
  State<CRUD> createState() => _CRUDState();
}

class _CRUDState extends State<CRUD> {
  ProductController productController = ProductController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    print("data call");
    await productController.fetchProduct();
    if (mounted) setState(() {});
  }

  productDialog({Data? existingProduct}) {
    TextEditingController productNameController = TextEditingController(
      text: existingProduct?.productName,
    );
    TextEditingController productIMGController = TextEditingController(
      text: existingProduct?.img,
    );
    TextEditingController productQTYController = TextEditingController(
      text: existingProduct?.qty?.toString(),
    );
    TextEditingController productUnitPriceController = TextEditingController(
      text: existingProduct?.unitPrice?.toString(),
    );
    TextEditingController productTotalPriceController = TextEditingController(
      text: existingProduct?.totalPrice?.toString(),
    );

    final bool isEditMode = existingProduct != null;
    final String dialogTitle = isEditMode ? 'Edit Product' : 'Add Product';
    final String buttonText = isEditMode ? 'Update' : 'Save';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(dialogTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: productNameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productIMGController,
                decoration: InputDecoration(labelText: 'Image'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productQTYController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'QTY'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productUnitPriceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Unit Price'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productTotalPriceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Total Price'),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      bool isSuccess = false;
                      final Data productData = Data(
                        sId: existingProduct?.sId,
                        productCode: existingProduct?.productCode,

                        productName: productNameController.text,
                        img: productIMGController.text,

                        qty: int.tryParse(productQTYController.text) ?? 0,
                        unitPrice: int.tryParse(productUnitPriceController.text) ?? 0,
                        totalPrice: int.tryParse(productTotalPriceController.text) ?? 0,
                      );

                      if (isEditMode) {
                        isSuccess = await productController.updateProduct(
                          productData,
                        );
                      } else {
                        isSuccess = await productController.createProduct(
                          productData,
                        );
                      }

                      Navigator.pop(context);
                      await fetchData();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isSuccess
                              ? isEditMode ? 'Product Updated' : 'Product Created'
                              : 'Something went Wrong....'),
                        ),
                      );
                    },
                    child: Text(
                      buttonText,
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Product from API',
        ),
        centerTitle: true,
      ),
      body: productController.isLoading
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        itemCount: productController.products.length,
        itemBuilder: (context, index) {
          final item = productController.products[index];
          return Card(
            child: Container(
              child: Column(
                children: [
                  SizedBox(
                    height: 140,
                    child: Image.network(item.img ?? 'https://placehold.co/140x140/000000/FFFFFF/png?text=No+Image'),
                  ),
                  Text(
                    item.productName.toString(),
                    style: TextStyle(
                      fontSize: 19,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text('Price: \$${item.unitPrice} | QTY: ${item.qty}'),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [

                      IconButton(
                        onPressed: () {

                          productDialog(existingProduct: item);
                        },
                        icon: Icon(Icons.edit, color: Colors.teal),
                      ),

                      IconButton(
                        onPressed: () async {
                          await productController
                              .deleteProduct(item.sId.toString())
                              .then((value) async {
                            if (value) {
                              await fetchData();
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(
                                SnackBar(
                                  content: Text('Product Deleted'),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Something went Wrong....',
                                  ),
                                ),
                              );
                            }
                          });
                        },
                        icon: Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          productDialog();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}