import 'dart:math';

import 'package:expense_tracker2/model/expense_data.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final provider = Provider.of<ExpenseData>(context);
  //total budget
  String? selectedCategory;

  //show budget dialog
  void _showBudgetDialog() {
    //controller
    final budgetController = TextEditingController(
      text: provider.budget.toString(),
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Update Budget'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: budgetController,
                decoration: InputDecoration(
                  hintText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.green),
                  ),
                ),
              ),
              Text("Current Budget:\$${provider.budget}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (budgetController.text.isNotEmpty) {
                  setState(() {
                    provider.budget = double.parse(budgetController.text);
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.deepPurple,
                      content: Center(child: Text('Budget updated!')),
                    ),
                  );
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  //show add Expense dialog
  void _showAddExpenseDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add New Expense',
                style: TextStyle(fontWeight: FontWeight.w400, fontSize: 24),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: 'Expense name',
                  prefixIcon: Icon(Icons.drive_file_rename_outline),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                decoration: InputDecoration(
                  hintText: 'Amount',
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                ),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(labelText: 'Category'),
                items:
                    [
                          'Shopping',
                          'Food & Drinks',
                          'Transportation',
                          'Bills',
                          'Medicine',
                        ]
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  selectedCategory = value;
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty &&
                      amountController.text.isNotEmpty) {
                    context.read<ExpenseData>().addExpense(
                      titleController.text,
                      double.parse(amountController.text),
                      selectedCategory!,
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text('Add Expense'),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseData>(
      builder: (context, value, child) {
        double spentPercentage = (value.totalExpense / (provider.budget)).clamp(
          0.0,
          1.0,
        );
        return Scaffold(
          backgroundColor: Colors.grey[300],
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //container
                my_card(spentPercentage, value),

                Padding(
                  padding: const EdgeInsets.only(left: 20,top: 20),
                  child: Text(
                    "Recent Transection",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                Expanded(
                  child: value.expense.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long_outlined),
                              Text('No Expense yet'),
                            ],
                          ),
                        )
                      : buildListView(value),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddExpenseDialog,
            child: Icon(Icons.add),
          ),
        );
      },
    );
  }

  ListView buildListView(ExpenseData value) {
    return ListView.builder(
                        itemCount: value.expense.length,
                        itemBuilder: (context, index) {
                          final expensed = value.expense[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: EdgeInsets.all(10),
                            margin: EdgeInsets.all(15),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  child: Icon(
                                    expensed.category == 'Shopping'
                                        ? Icons.shopping_bag
                                        : expensed.category == 'Food & Drinks'
                                        ? Icons.fastfood
                                        : expensed.category ==
                                              'Transportation'
                                        ? Icons.car_crash
                                        : Icons.receipt_long,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(expensed.title,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),),
                                    const SizedBox(height: 5),
                                    Text(DateTime.now().toString(),style: TextStyle(color: Colors.grey[500]),),
                                  ],
                                ),
                                const SizedBox(width: 54,),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                    padding: EdgeInsets.all(5),
                                    child: Text("\$${expensed.amount.toString()}",style: TextStyle(fontWeight: FontWeight.bold),)),

                                Spacer(),
                                GestureDetector(
                                  onTap: () {
                                    provider.deleteExpense(expensed.id);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: EdgeInsets.all(12),
                                    child: Icon(Icons.delete_forever_outlined),
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      );
  }


  Container my_card(double spentPercentage, ExpenseData value) {
    return Container(
      decoration: BoxDecoration(
        // color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple,
            Colors.deepPurple.shade500,
            Colors.deepPurple.shade200,
          ],
        ),
      ),
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Balance',
                style: TextStyle(color: Colors.white),
              ),
              IconButton(
                onPressed: _showBudgetDialog,
                icon: Icon(Icons.edit, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            "\$${provider.totalBalance}",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 27,
            ),
          ),
          const SizedBox(height: 19),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Budget: \$${provider.totalBalance.toStringAsFixed(2)}",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                "\$${(spentPercentage * 100).toStringAsFixed(1)}% Spent",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // expense line with percentage
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 10,
              color: Colors.deepPurple[200],
              value: spentPercentage,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation(
                spentPercentage > 0.9
                    ? Colors.red
                    : spentPercentage > 0.7
                    ? Colors.orange
                    : Colors.green,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.arrow_upward, color: Colors.green),
                  Text(
                    "Budget: \$${provider.budget.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.arrow_downward, color: Colors.pink),
                  Text(
                    "Expense: \$${value.totalExpense.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
