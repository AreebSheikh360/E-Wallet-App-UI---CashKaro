// lib/user_data.dart

/// Ye ek fake in-memory database hai
/// Isme hum user ke details store karte hain — including full name, dob, email, password, cardNumber
library;


// Har user ka record Map ke form me store hoga: 
// { "firstName": "...", "lastName": "...", "dob": "...", "email": "...", "password": "...", "cardNumber": "..." }

List<Map<String, dynamic>> registeredUsers = [];
