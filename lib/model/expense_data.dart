
import 'package:expense_tracker2/model/expense.dart';
import 'package:flutter/cupertino.dart';

class ExpenseData extends ChangeNotifier{
  //list of all expense
   final List<Expense> _allExpense = [];

   //budget
  double budget =0.0;
  //total balance

  //get the list of expense
  List<Expense> get expense{
    return _allExpense;
  }
  //add a expense
  void addExpense(String title,double amount,String category){
      final expense = Expense(title: title, amount: amount,date: DateTime.now(), category: category);
      _allExpense.add(expense);
      notifyListeners();
  }
  //remove a expense
   void deleteExpense(String id){
     _allExpense.removeWhere((expense) => expense.id == id,);
     notifyListeners();
   }

   double get totalExpense{
     return _allExpense.fold(0, (previousValue, expense) => previousValue + expense.amount,);
   }
  //total balance after expense
  double get totalBalance{
    return budget - totalExpense ;
  }



}