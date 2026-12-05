# Set up the cloud services

The app keeps account authentication in Firebase, stores garden records in Cloud Firestore, and stores uploaded photo files in Supabase Storage. Supabase's client settings are passed at run time; do not put a Supabase secret/service-role key in the mobile app.

## Firebase Cloud Firestore

1. Open the existing Firebase project `garden-planner-bb9c1` in Firebase Console.
2. If the FlutterFire command is not installed yet, run `dart pub global activate flutterfire_cli`. Then run `flutterfire configure --project=garden-planner-bb9c1` in the project terminal and select Android. This refreshes the Firebase config after adding Firestore.
3. Open **Build → Firestore Database** and create a database if one does not exist. Choose a nearby region; the region cannot be changed later.
4. In **Firestore Database → Rules**, publish the rules from `firestore.rules` (or use Firebase CLI `firebase deploy --only firestore:rules`).
5. Run the app and sign in. The app creates the per-user `users/{Firebase UID}` subcollections (`zones`, `plants`, `tasks`, and `galleryEntries`) as records are written.

## Supabase Storage for photos

1. Create a Supabase account and a Free project. The Free tier currently includes 1 GB of file storage. Inactive free projects can pause, and may need to be resumed in the Supabase dashboard.
2. In **Storage**, create a bucket with the exact name `garden-images`; set it to **Public** so the app can display the returned image URLs. Set a 5 MB file limit and allow image MIME types only.
3. In **Storage → Policies**, add an INSERT policy on `storage.objects` for role `anon` with this condition (or run the SQL in the Supabase SQL Editor):

```sql
create policy "Allow course demo photo uploads"
on storage.objects
for insert
to anon
with check (bucket_id = 'garden-images');
```

Files are readable to anyone who has their URL because this bucket is public. The `anon` INSERT policy also lets anyone with the app's public key upload; Supabase does not verify Firebase Auth or the UID path in this setup. This simple policy is suitable only for the course demo and non-sensitive garden photos.

4. In the Supabase project's **Connect** or **API Keys** panel, copy the Project URL and the publishable key (`sb_publishable_...`). Do not copy a secret/service-role key.
5. Run Flutter with:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SB_PUBLISHABLE_KEY
```

If you start the app from VS Code, add those same two `--dart-define=...` values to the Flutter launch configuration's `toolArgs` or pass them through the Run and Debug configuration. With no values, the app still runs and asset photos work, but uploads from the device report that Supabase is not configured.

## Photo behavior

Plant photos and growth-journal photos can use bundled sample assets or an image selected from the device. Device images are uploaded to Supabase Storage; the returned public URL is saved with the corresponding Firestore record. The app resizes selected images and rejects files larger than 5 MB.

Existing demo assets are not uploaded automatically. Existing garden records saved only in SharedPreferences are not migrated automatically; the Firestore account starts with demo data the first time it is opened.
