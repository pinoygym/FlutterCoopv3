# Loan Management System

A professional and modern Flutter application designed for Cooperative Loan Management. This system provides a comprehensive suite of tools for managing members, processing loans, and tracking cooperative activities with a premium user experience.

## ✨ Features

-   **🔐 Secure Authentication**: Robust login and registration flow powered by Supabase Auth, including persistent sessions ("Remember Me").
-   **👥 Member Management**: Complete lifecycle management of cooperative members, featuring detailed profiles and searchable lists.
-   **💰 Loan Lifecycle**: Streamlined loan application, approval, and tracking system, localized for **Philippine Peso (PHP)**.
-   **🏢 Cooperative Center**: Centralized management for cooperative branches and organizational units.
-   **📊 Analytics Dashboard**: Real-time insights into membership growth, loan distributions, and cooperative performance.
-   **🤳 QR Interaction**: Integrated QR code generator and scanner for quick member identification and data access.
-   **📥 Communication**: In-app notifications and messaging (Inbox) for real-time updates.

## 🎨 Design Philosophy

The application follows a premium design aesthetic:
-   **Heritage Green** (`#004D20`): Symbolizing growth and stability.
-   **Heritage Gold** (`#D4AF37`): Representing value and excellence.
-   **Modern Typography**: Utilizing the **Inter** font for superior readability and a clean, modern feel.

## 🛠 Tech Stack

-   **Frontend**: [Flutter](https://flutter.dev) (Material 3)
-   **State Management**: [Riverpod](https://riverpod.dev) & [Provider](https://pub.dev/packages/provider)
-   **Backend-as-a-Service**: [Supabase](https://supabase.com) (Database, Auth, Storage)
-   **Key Libraries**:
    *   `supabase_flutter`: For backend interaction.
    *   `mobile_scanner`: For high-performance QR/Barcode scanning.
    *   `qr_flutter`: For dynamic QR code generation.
    *   `flutter_dotenv`: For secure environment variable management.

## 🚀 Getting Started

### Prerequisites

-   Flutter SDK (^3.9.2)
-   Supabase Project
-   CocoaPods (for iOS)
-   Android Studio (for Android)

### Setup

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/zazakia/FlutterCoopv3.git
    cd FlutterCoopv3
    ```

2.  **Environment Variables**:
    Create a `.env` file in the root directory based on `env.example`:
    ```env
    SUPABASE_URL=your_project_url
    SUPABASE_ANON_KEY=your_anon_key
    ```

3.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

4.  **Run the App**:
    ```bash
    flutter run
    ```

## 📂 Project Structure

```text
lib/
├── data/          # Models and repositories
├── database/      # Local database logic
├── features/      # Feature-based modular architecture
│   ├── auth/      # Authentication & Authorization
│   ├── member/    # Member management screens
│   ├── loan/      # Loan processing logic
│   └── ...        # Other business modules
├── providers/     # Global state providers
└── main.dart      # Application entry point
```

## ⚖️ License

This project is proprietary and for internal use only.
