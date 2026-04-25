import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black12.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome to FinGuard",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),

                Text(
                  "FinGuard is a safety and financial assistance application designed "
                  "to help elderly users manage alerts, accounts, and secure access. "
                  "By using this app, you agree to the following terms.",
                  style: TextStyle(
                    height: 1.5,
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 20),

                _sectionTitle("1. User Responsibilities"),
                _sectionText(
                  "Users must ensure that the information provided is accurate. "
                  "FinGuard must be used for lawful and secure purposes only.",
                ),

                _sectionTitle("2. Data Privacy"),
                _sectionText(
                  "All personal information is protected and will not be shared "
                  "without user consent. FinGuard follows strict privacy guidelines.",
                ),

                _sectionTitle("3. Security Notice"),
                _sectionText(
                  "FinGuard includes safety features, but users should remain cautious "
                  "about sharing sensitive information online.",
                ),

                _sectionTitle("4. Limitations"),
                _sectionText(
                  "FinGuard provides assistance tools but should not replace "
                  "professional financial or medical advice.",
                ),

                const SizedBox(height: 25),
                Center(
                  child: Text(
                    "© 2025 FinGuard. All rights reserved.",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _sectionText(String text) {
    return Text(
      text,
      style: TextStyle(height: 1.5, fontSize: 14, color: Colors.grey.shade700),
    );
  }
}
