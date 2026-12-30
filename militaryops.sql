-- ============================================================================
--  Military Operations Management System  -  MySQL / MariaDB (XAMPP) database
--  How to import: start MySQL in XAMPP > open http://localhost/phpmyadmin >
--  click "Import" > choose this file > Go.   (Re-importing resets all data.)
-- ============================================================================
CREATE DATABASE IF NOT EXISTS `militaryops` DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
USE `militaryops`;
SET NAMES utf8;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `messages`;
DROP TABLE IF EXISTS `budget`;
DROP TABLE IF EXISTS `incidents`;
DROP TABLE IF EXISTS `maintenance`;
DROP TABLE IF EXISTS `weapons`;
DROP TABLE IF EXISTS `medical`;
DROP TABLE IF EXISTS `training`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `deployments`;
DROP TABLE IF EXISTS `aars`;
DROP TABLE IF EXISTS `equipment`;
DROP TABLE IF EXISTS `personnel`;
DROP TABLE IF EXISTS `intel`;
DROP TABLE IF EXISTS `supplies`;
DROP TABLE IF EXISTS `operations`;
DROP TABLE IF EXISTS `assets`;
DROP TABLE IF EXISTS `units`;
DROP TABLE IF EXISTS `login_log`;
DROP TABLE IF EXISTS `users`;

-- ---------------------------------------------------------------- LOGIN
-- Passwords are stored as SHA-256 hashes (SHA2(...,256)); the readable
-- password is shown in the INSERT below so you can change it easily.
CREATE TABLE `users` (
  `username`  VARCHAR(30)  NOT NULL,
  `fullname`  VARCHAR(60)  NOT NULL,
  `clearance` VARCHAR(20)  NOT NULL,
  `role`      VARCHAR(30)  NOT NULL,
  `password`  VARCHAR(64)  NOT NULL,
  PRIMARY KEY (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `login_log` (
  `logid`    INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(30) NOT NULL,
  `role`     VARCHAR(30) NOT NULL,
  `success`  TINYINT NOT NULL DEFAULT 0,
  `logtime`  DATETIME NOT NULL,
  PRIMARY KEY (`logid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ---------------------------------------------------------------- CORE FORMS
CREATE TABLE `units` (
  `unitid`   VARCHAR(10) NOT NULL,
  `name`     VARCHAR(60) NOT NULL,
  `co`       VARCHAR(60) NOT NULL,
  `strength` INT NOT NULL DEFAULT 0,
  `status`   VARCHAR(20) NOT NULL,
  PRIMARY KEY (`unitid`),
  UNIQUE KEY `uq_units_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `assets` (
  `assetid` VARCHAR(10) NOT NULL,
  `name`    VARCHAR(60) NOT NULL,
  `type`    VARCHAR(20) NOT NULL,
  `status`  VARCHAR(20) NOT NULL,
  `location` VARCHAR(60) NOT NULL,
  PRIMARY KEY (`assetid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `operations` (
  `opname`    VARCHAR(60) NOT NULL,
  `optype`    VARCHAR(30) NOT NULL,
  `opdate`    DATE NOT NULL,
  `personnel` INT NOT NULL DEFAULT 0,
  `status`    VARCHAR(20) NOT NULL,
  PRIMARY KEY (`opname`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `supplies` (
  `supplyid` VARCHAR(10) NOT NULL,
  `item`     VARCHAR(60) NOT NULL,
  `type`     VARCHAR(20) NOT NULL,
  `quantity` INT NOT NULL DEFAULT 0,
  `supdate`  DATE NOT NULL,
  `status`   VARCHAR(20) NOT NULL,
  PRIMARY KEY (`supplyid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `intel` (
  `reportid` VARCHAR(10) NOT NULL,
  `repdate`  DATE NOT NULL,
  `source`   VARCHAR(60) NOT NULL,
  `level`    VARCHAR(20) NOT NULL,
  `data`     VARCHAR(100) NULL,
  `summary`  TEXT NOT NULL,
  PRIMARY KEY (`reportid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `personnel` (
  `soldierid`      VARCHAR(10) NOT NULL,
  `name`           VARCHAR(60) NOT NULL,
  `soldierrank`    VARCHAR(10) NOT NULL,
  `specialization` VARCHAR(30) NULL,
  `unit`           VARCHAR(60) NULL,
  PRIMARY KEY (`soldierid`),
  CONSTRAINT `fk_personnel_unit` FOREIGN KEY (`unit`) REFERENCES `units` (`name`) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `equipment` (
  `eqid`        VARCHAR(10) NOT NULL,
  `name`        VARCHAR(60) NOT NULL,
  `category`    VARCHAR(30) NOT NULL,
  `eqcondition` VARCHAR(20) NOT NULL,
  `stock`       INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`eqid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `aars` (
  `aarid`    VARCHAR(10) NOT NULL,
  `opname`   VARCHAR(60) NOT NULL,
  `aardate`  DATE NOT NULL,
  `findings` TEXT NOT NULL,
  `lessons`  TEXT NULL,
  PRIMARY KEY (`aarid`),
  CONSTRAINT `fk_aars_op` FOREIGN KEY (`opname`) REFERENCES `operations` (`opname`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ---------------------------------------------------------------- NEW FORMS
CREATE TABLE `deployments` (
  `depid`     VARCHAR(10) NOT NULL,
  `unitname`  VARCHAR(60) NOT NULL,
  `opname`    VARCHAR(60) NOT NULL,
  `location`  VARCHAR(60) NOT NULL,
  `startdate` DATE NOT NULL,
  `enddate`   DATE NOT NULL,
  `status`    VARCHAR(20) NOT NULL,
  PRIMARY KEY (`depid`),
  CONSTRAINT `fk_dep_unit` FOREIGN KEY (`unitname`) REFERENCES `units` (`name`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_dep_op`   FOREIGN KEY (`opname`)   REFERENCES `operations` (`opname`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `orders` (
  `orderid`   VARCHAR(10) NOT NULL,
  `opname`    VARCHAR(60) NOT NULL,
  `unitname`  VARCHAR(60) NOT NULL,
  `task`      VARCHAR(200) NOT NULL,
  `priority`  VARCHAR(20) NOT NULL,
  `issuedate` DATE NOT NULL,
  `issuedby`  VARCHAR(60) NOT NULL,
  `status`    VARCHAR(20) NOT NULL,
  PRIMARY KEY (`orderid`),
  CONSTRAINT `fk_ord_op`   FOREIGN KEY (`opname`)   REFERENCES `operations` (`opname`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_ord_unit` FOREIGN KEY (`unitname`) REFERENCES `units` (`name`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `training` (
  `trainid`   VARCHAR(10) NOT NULL,
  `soldierid` VARCHAR(10) NOT NULL,
  `course`    VARCHAR(80) NOT NULL,
  `startdate` DATE NOT NULL,
  `enddate`   DATE NOT NULL,
  `status`    VARCHAR(20) NOT NULL,
  PRIMARY KEY (`trainid`),
  CONSTRAINT `fk_train_sol` FOREIGN KEY (`soldierid`) REFERENCES `personnel` (`soldierid`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `medical` (
  `medid`      VARCHAR(10) NOT NULL,
  `soldierid`  VARCHAR(10) NOT NULL,
  `checkdate`  DATE NOT NULL,
  `bloodgroup` VARCHAR(5) NOT NULL,
  `fitness`    VARCHAR(20) NOT NULL,
  `notes`      VARCHAR(200) NULL,
  PRIMARY KEY (`medid`),
  CONSTRAINT `fk_med_sol` FOREIGN KEY (`soldierid`) REFERENCES `personnel` (`soldierid`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `weapons` (
  `weaponid` VARCHAR(10) NOT NULL,
  `name`     VARCHAR(60) NOT NULL,
  `type`     VARCHAR(20) NOT NULL,
  `serialno` VARCHAR(30) NOT NULL,
  `status`   VARCHAR(20) NOT NULL,
  `issuedto` VARCHAR(10) NULL,
  PRIMARY KEY (`weaponid`),
  UNIQUE KEY `uq_weapons_serial` (`serialno`),
  CONSTRAINT `fk_wpn_sol` FOREIGN KEY (`issuedto`) REFERENCES `personnel` (`soldierid`) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `maintenance` (
  `mntid`      VARCHAR(10) NOT NULL,
  `assetid`    VARCHAR(10) NOT NULL,
  `issue`      VARCHAR(200) NOT NULL,
  `reportdate` DATE NOT NULL,
  `cost`       DECIMAL(10,2) NOT NULL DEFAULT 0,
  `status`     VARCHAR(20) NOT NULL,
  PRIMARY KEY (`mntid`),
  CONSTRAINT `fk_mnt_asset` FOREIGN KEY (`assetid`) REFERENCES `assets` (`assetid`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `incidents` (
  `incid`       VARCHAR(10) NOT NULL,
  `incdate`     DATE NOT NULL,
  `opname`      VARCHAR(60) NOT NULL,
  `inctype`     VARCHAR(30) NOT NULL,
  `severity`    VARCHAR(20) NOT NULL,
  `description` VARCHAR(250) NOT NULL,
  `status`      VARCHAR(20) NOT NULL,
  PRIMARY KEY (`incid`),
  CONSTRAINT `fk_inc_op` FOREIGN KEY (`opname`) REFERENCES `operations` (`opname`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `budget` (
  `budid`     VARCHAR(10) NOT NULL,
  `opname`    VARCHAR(60) NOT NULL,
  `category`  VARCHAR(30) NOT NULL,
  `allocated` DECIMAL(12,2) NOT NULL DEFAULT 0,
  `spent`     DECIMAL(12,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (`budid`),
  CONSTRAINT `fk_bud_op` FOREIGN KEY (`opname`) REFERENCES `operations` (`opname`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `messages` (
  `msgid`     VARCHAR(10) NOT NULL,
  `sender`    VARCHAR(30) NOT NULL,
  `recipient` VARCHAR(30) NOT NULL,
  `subject`   VARCHAR(100) NOT NULL,
  `body`      TEXT NOT NULL,
  `sentdate`  DATETIME NOT NULL,
  `priority`  VARCHAR(20) NOT NULL,
  `isread`    TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`msgid`),
  CONSTRAINT `fk_msg_from` FOREIGN KEY (`sender`)    REFERENCES `users` (`username`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_msg_to`   FOREIGN KEY (`recipient`) REFERENCES `users` (`username`) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
--  DATA
-- ============================================================================

-- Logins.  admin / admin123   and the five officers below all use 123111
INSERT INTO `users` (`username`,`fullname`,`clearance`,`role`,`password`) VALUES
('admin',     'Col. Ramirez',   'Top Secret',  'Administrator',       SHA2('admin123',256)),
('commander', 'Gen. Kato',      'Top Secret',  'Commander',           SHA2('123111',256)),
('operations','Maj. Nakato',    'Secret',      'Operations Officer',  SHA2('123111',256)),
('intel',     'Capt. Okello',   'Secret',      'Intelligence Officer',SHA2('123111',256)),
('logistics', 'Lt. Mwesigwa',   'Confidential','Logistics Officer',   SHA2('123111',256)),
('personnel', 'Capt. Namubiru', 'Confidential','Personnel Officer',   SHA2('123111',256)),
('commander2', 'Brig. Akello', 'Top Secret', 'Commander', SHA2('123111',256)),
('operations2', 'Maj. Ssali', 'Secret', 'Operations Officer', SHA2('123111',256)),
('intel2', 'Capt. Atim', 'Secret', 'Intelligence Officer', SHA2('123111',256)),
('logistics2', 'Lt. Byaruhanga', 'Confidential', 'Logistics Officer', SHA2('123111',256));

INSERT INTO `units` (`unitid`,`name`,`co`,`strength`,`status`) VALUES
('C001','Alpha Co.',   'Maj. Johnson',  100,'Deployed'),
('C002','Bravo Co.',   'Capt. Roberts',  85,'Ready'),
('C003','Charlie Co.', 'Maj. Lindsey',   90,'Training'),
('C004','Delta Co.',   'Capt. Kiggundu', 75,'Ready'),
('C005','Support Bn.', 'Maj. Kizza',    120,'Standby');

INSERT INTO `assets` (`assetid`,`name`,`type`,`status`,`location`) VALUES
('A001','Armoured Transport 01','Vehicle','Active','Camp Bastion'),
('A002','Field Radio Set','Comms','Deployed','Forward Base'),
('A003','Utility Truck 07','Vehicle','Maintenance','Motor Pool'),
('A004','Command Tent Kit','Other','Active','Camp Bastion'),
('A005','Recon Helicopter 02','Aircraft','Active','Airfield North'),
('A006','Satellite Terminal','Comms','Active','Command Post');

INSERT INTO `operations` (`opname`,`optype`,`opdate`,`personnel`,`status`) VALUES
('OP SHADOW','Joint Task Force','2026-10-17',500,'Active'),
('OP HORIZON','Training Exercise','2026-10-05',120,'Ended'),
('OP SUNRISE','Humanitarian Relief','2026-11-20',150,'Planned');

INSERT INTO `supplies` (`supplyid`,`item`,`type`,`quantity`,`supdate`,`status`) VALUES
('SP001','Rations','Rations',10000,'2026-10-12','Delivered'),
('SP002','Fuel','Fuel',18000,'2026-10-15','In Transit'),
('SP003','Medical Kit','Medical',200,'2026-10-17','Requested'),
('SP004','Field Radio','Spare Parts',10,'2026-11-02','Requested');

INSERT INTO `intel` (`reportid`,`repdate`,`source`,`level`,`data`,`summary`) VALUES
('IR001','2026-10-05','Patrol Recon','Restricted','Grid 12-44','Route clear of obstacles.'),
('IR002','2026-10-09','Liaison Office','Confidential','Sector 7','Local contacts report normal activity.'),
('IR003','2026-10-15','Signals Unit','Secret','Net 3','Communication relay needs a backup link.'),
('IR004','2026-11-03','Border Patrol','Confidential','Grid 21-08','Increased vehicle movement near the northern crossing.');

INSERT INTO `personnel` (`soldierid`,`name`,`soldierrank`,`specialization`,`unit`) VALUES
('S001','Chen, A.','Sgt.','Medic','Alpha Co.'),
('S002','Lopez, M.','Cpl.','Signals','Bravo Co.'),
('S003','Okello, P.','Pvt.','Engineer','Charlie Co.'),
('S004','Mukasa, D.','Lt.','Infantry','Alpha Co.'),
('S005','Nabirye, G.','Cpl.','Logistics','Support Bn.'),
('S006','Kato, R.','Sgt.','Intelligence','Delta Co.'),
('S007','Atim, J.','Pvt.','Infantry','Bravo Co.'),
('S008','Ssemakula, T.','Capt.','Infantry','Delta Co.'),
('S009','Namuli, E.','Cpl.','Medic','Support Bn.'),
('S010','Byaruhanga, F.','Sgt.','Engineer','Charlie Co.');

INSERT INTO `equipment` (`eqid`,`name`,`category`,`eqcondition`,`stock`) VALUES
('E301','Field Radio','Communications','Serviceable',25),
('E302','Medical Kit','Medical','Serviceable',40),
('E303','Generator','Engineering','Needs Repair',6),
('E304','Binoculars','Other','Serviceable',30),
('E305','Tactical Vest','Other','Serviceable',120),
('E306','Water Purifier','Engineering','Serviceable',14);

INSERT INTO `aars` (`aarid`,`opname`,`aardate`,`findings`,`lessons`) VALUES
('AAR001','OP HORIZON','2026-10-12','Radio delays at checkpoint 2.','Add a relay station on future exercises.');

INSERT INTO `deployments` (`depid`,`unitname`,`opname`,`location`,`startdate`,`enddate`,`status`) VALUES
('D001','Alpha Co.','OP SHADOW','Forward Base','2026-10-17','2026-12-17','Active'),
('D002','Delta Co.','OP SHADOW','Northern Crossing','2026-10-20','2026-11-30','Active'),
('D003','Bravo Co.','OP HORIZON','Training Ground','2026-10-05','2026-10-12','Completed'),
('D004','Support Bn.','OP SUNRISE','Relief Depot','2026-11-20','2026-12-10','Planned');

INSERT INTO `orders` (`orderid`,`opname`,`unitname`,`task`,`priority`,`issuedate`,`issuedby`,`status`) VALUES
('OR001','OP SHADOW','Alpha Co.','Secure the forward base perimeter.','High','2026-10-17','Gen. Kato','In Progress'),
('OR002','OP SHADOW','Delta Co.','Patrol the northern crossing every six hours.','Critical','2026-10-20','Maj. Nakato','Acknowledged'),
('OR003','OP SUNRISE','Support Bn.','Prepare relief supplies for transport.','Medium','2026-11-10','Maj. Nakato','Issued'),
('OR004','OP HORIZON','Bravo Co.','Complete the signals exercise.','Low','2026-10-05','Gen. Kato','Completed');

INSERT INTO `training` (`trainid`,`soldierid`,`course`,`startdate`,`enddate`,`status`) VALUES
('T001','S001','Advanced Field Medicine','2026-09-01','2026-09-30','Passed'),
('T002','S002','Signals Encryption','2026-10-01','2026-10-15','Passed'),
('T003','S003','Bridge Engineering','2026-11-02','2026-12-02','In Progress'),
('T004','S007','Basic Infantry Tactics','2026-11-15','2026-12-15','Scheduled'),
('T005','S006','Intelligence Analysis','2026-08-10','2026-09-10','Failed'),
('T006','S004','Leadership Course','2026-11-01','2026-11-28','In Progress');

INSERT INTO `medical` (`medid`,`soldierid`,`checkdate`,`bloodgroup`,`fitness`,`notes`) VALUES
('M001','S001','2026-10-02','O+','Fit','Annual check complete.'),
('M002','S002','2026-10-03','A+','Fit','No issues.'),
('M003','S003','2026-10-20','B+','Limited Duty','Light duty for two weeks.'),
('M004','S004','2026-10-04','O-','Fit','Cleared for deployment.'),
('M005','S007','2026-11-05','AB+','Recovering','Recovering from minor injury.'),
('M006','S009','2026-10-28','A-','Fit','Booster vaccination given.');

INSERT INTO `weapons` (`weaponid`,`name`,`type`,`serialno`,`status`,`issuedto`) VALUES
('W001','Service Rifle','Rifle','SR-100234','Issued','S004'),
('W002','Service Rifle','Rifle','SR-100235','In Armory',NULL),
('W003','Sidearm','Pistol','SA-550101','Issued','S008'),
('W004','Light Machine Gun','Machine Gun','MG-220045','In Armory',NULL),
('W005','Service Rifle','Rifle','SR-100236','Under Repair',NULL);

INSERT INTO `maintenance` (`mntid`,`assetid`,`issue`,`reportdate`,`cost`,`status`) VALUES
('MT001','A003','Engine overheating and brake wear.','2026-10-28',1250.00,'In Progress'),
('MT002','A001','Routine 10,000 km service.','2026-10-10',480.00,'Completed'),
('MT003','A005','Rotor inspection due.','2026-11-08',2100.00,'Reported');

INSERT INTO `incidents` (`incid`,`incdate`,`opname`,`inctype`,`severity`,`description`,`status`) VALUES
('INC001','2026-10-21','OP SHADOW','Equipment Failure','Medium','Generator failed at the forward base.','Resolved'),
('INC002','2026-10-30','OP SHADOW','Security Breach','High','Unidentified vehicle approached the northern crossing.','Investigating'),
('INC003','2026-11-06','OP HORIZON','Accident','Low','Minor vehicle collision in the motor pool.','Open');

INSERT INTO `budget` (`budid`,`opname`,`category`,`allocated`,`spent`) VALUES
('B001','OP SHADOW','Fuel',50000.00,32000.00),
('B002','OP SHADOW','Rations',30000.00,29500.00),
('B003','OP SHADOW','Transport',20000.00,21500.00),
('B004','OP HORIZON','Equipment',8000.00,7200.00),
('B005','OP SUNRISE','Rations',15000.00,0.00);

INSERT INTO `messages` (`msgid`,`sender`,`recipient`,`subject`,`body`,`sentdate`,`priority`,`isread`) VALUES
('MSG001','commander','operations','OP SHADOW update','Send me the daily status of the northern crossing patrols.','2026-11-10 08:30:00','High',0),
('MSG002','intel','commander','Border movement','New report IR004 is ready for your review.','2026-11-03 14:10:00','Normal',1),
('MSG003','logistics','admin','Fuel delivery','Fuel shipment SP002 is still in transit.','2026-11-12 09:45:00','Normal',0),
('MSG004','admin','personnel','Training schedule','Please confirm the November training schedule.','2026-11-14 11:00:00','Low',0);

INSERT INTO `login_log` (`username`,`role`,`success`,`logtime`) VALUES
('admin','Administrator',1,'2026-11-14 07:55:00'),
('commander','Commander',1,'2026-11-14 08:20:00'),
('intel','Intelligence Officer',0,'2026-11-14 09:02:00');
