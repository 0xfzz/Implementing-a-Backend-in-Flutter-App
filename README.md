# Implementing-a-Backend-in-Flutter-App
### Setup
1. Create an account on [Appwrite](https://appwrite.io/).
2. Set up a new project in the Appwrite console.
3. Get Api Key from the project settings.
4. Run the provided PowerShell script `setup_appwrite_collections_clean.ps1` to create necessary collections and indexes in your Appwrite database. Make sure to replace the placeholder values in the script with your actual project ID, database ID, and API key.
5. Change the endpoint, project ID, database ID, and API key in `lib/config/appwrite_constants.dart` to match your Appwrite setup.
   
### Running the App
1. Ensure you have Flutter installed on your machine.
2. Install dependencies by running:
   ```
   flutter pub get
   ```
3. Run the app using:
   ```
    flutter run
    ```