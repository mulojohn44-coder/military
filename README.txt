MILITARY OPERATIONS MANAGEMENT SYSTEM  (C++/CLI WinForms + MySQL)
===================================================================

1. SET UP THE DATABASE
   a) Start Apache and MySQL in the XAMPP control panel.
   b) Open http://localhost/phpmyadmin  >  Import  >  choose militaryops.sql  >  Go.
      (Importing again resets all data to the sample data.)

2. INSTALL THE MYSQL ODBC DRIVER (nothing to add to the project references)
   Install "MySQL Connector/ODBC" - choose the 32-bit (x86) version, because the project is built
   as Win32. The driver is found automatically; System.Data.Odbc is already part of System.Data.dll.

3. CHECK THE CONNECTION SETTINGS (only if yours differ)
   Open Db.h. The values at the top of ConnStr() are driver (empty = detect automatically), server,
   port, database, user and password. XAMPP defaults (localhost, 3306, militaryops, root, empty
   password) are already set. If the driver is not found, type its exact name into "driver", for
   example MySQL ODBC 5.3 Unicode Driver (see ODBC Data Source Administrator, Drivers tab, 32-bit).
   Db.h is the only file that talks about the connection. It holds no data and no calculations;
   every form has its own SQL and its own calculations. DataStore.h no longer exists.

4. BUILD AND RUN (Visual Studio 2010, Debug | Win32)

LOGINS  (choose the matching role in the "Login as" list)
   Username      Password   Role
   admin         admin123   Administrator          (all screens)
   commander     123111     Commander              (everything except User Accounts)
   operations    123111     Operations Officer
   intel         123111     Intelligence Officer
   logistics     123111     Logistics Officer
   personnel     123111     Personnel Officer
   Passwords are stored as SHA-256 hashes made by MySQL: SHA2('123111',256).
   Every login attempt (success or failure) is written to the login_log table.

SCREENS (20 modules, opened from the dashboard)
   Existing : Mission Control (operations), Assets, Personnel, Equipment, Unit Status,
              Logistics, Intelligence, After-Action Review
   New      : Unit Deployments, Mission Orders, Training, Medical Records, Armory Register,
              Maintenance, Incident Reports, Operation Budget, Secure Messages,
              Summary Reports, User Accounts, Audit Log

HOW THE SCREENS ARE LINKED (all through the database)
   - Personnel.unit, Deployments, Orders  -> units
   - Deployments, Orders, Incidents, Budget, AAR -> operations
   - Training, Medical, Armory holder -> personnel
   - Maintenance -> assets;  Messages -> users
   - Ending an operation closes its deployments and frees its units.
   - Activate / Recall on a deployment sets the unit to Deployed / Ready.
   - Delivering a shipment (Logistics > Track) adds to the equipment stock of the same name.
   - Reporting a fault sets the asset to Maintenance; completing the repair sets it back to Active.
   - Unit alerts and escalated incidents create intelligence reports.
   - An armory item cannot be issued to a soldier whose latest medical record is Unfit.
   Foreign keys keep this consistent: renaming a unit renames it everywhere, deleting a unit
   or operation removes the records that depend on it (the confirmation says so).
