package com.expensetracker.controller;

import com.expensetracker.model.Expense;
import com.expensetracker.model.User;
import com.expensetracker.repository.ExpenseRepository;
import com.expensetracker.repository.UserRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/expenses")
public class ExpenseController {

    private final ExpenseRepository expenseRepository;
    private final UserRepository userRepository;

    public ExpenseController(ExpenseRepository expenseRepository, UserRepository userRepository) {
        this.expenseRepository = expenseRepository;
        this.userRepository = userRepository;
    }

    // Add a new expense for a user
    @PostMapping("/add/{userId}")
    public Expense addExpense(@PathVariable("userId") UUID userId, @RequestBody Expense expense) {
        User user = userRepository.findById(userId).orElseThrow();
        expense.setUser(user);
        return expenseRepository.save(expense);
    }

    // List all expenses for a user
    @GetMapping("/user/{userId}")
    public List<Expense> getUserExpenses(@PathVariable("userId") UUID userId) {
        User user = userRepository.findById(userId).orElseThrow();
        return expenseRepository.findByUser(user);
    }

    // List all expenses total
    @GetMapping
    public List<Expense> getAllExpenses() {
        return expenseRepository.findAll();
    }
}
