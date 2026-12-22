SET NOCOUNT ON;
DROP TABLE IF EXISTS dbo.gbif_staging;

CREATE TABLE dbo.gbif_staging (
    occurrenceID NVARCHAR(255) PRIMARY KEY,
    scientificName NVARCHAR(255),
    speciesKey INT,
    decimalLatitude DECIMAL(10,7),
    decimalLongitude DECIMAL(10,7),
    eventDate NVARCHAR(50),
    verbatimEventDate NVARCHAR(50),
    year INT,
    month INT,
    day INT,
    stateProvince NVARCHAR(100),
    countryCode NVARCHAR(10),
    datasetKey NVARCHAR(255),
    institutionCode NVARCHAR(100),
    ownerInstitutionCode NVARCHAR(100),
    basisOfRecord NVARCHAR(50),
    coordinateUncertaintyInMeters DECIMAL(10,2),
    coordinatePrecision DECIMAL(10,5),
    minimumElevationInMeters DECIMAL(10,2),
    maximumElevationInMeters DECIMAL(10,2),
    minimumDepthInMeters DECIMAL(10,2),
    maximumDepthInMeters DECIMAL(10,2),
    genus NVARCHAR(100),
    family NVARCHAR(100),
    order_ NVARCHAR(100),
    class NVARCHAR(100),
    phylum NVARCHAR(100),
    kingdom NVARCHAR(100),
    taxonRank NVARCHAR(50),
    recordedBy NVARCHAR(255),
    identifiedBy NVARCHAR(255),
    preparations NVARCHAR(50),
    catalogNumber NVARCHAR(100),
    recordNumber NVARCHAR(100),
    occurrenceRemarks NVARCHAR(MAX),
    dynamicProperties NVARCHAR(MAX)
);

-- Insert 50+ records covering Canada
-- Includes standard valid records as well as specific edge cases designed to test:
-- 1. Valid Canadian records across all provinces
-- 2. Out of bounds coordinates (Extreme Lat) and NULL coordinates
-- 3. Future dates (filtered out)
-- 4. Partial dates (Year only, missing month/day)
-- 5. Non-Canadian records (US) to test geographic filtering
INSERT INTO dbo.gbif_staging (occurrenceID, scientificName, speciesKey, decimalLatitude, decimalLongitude, eventDate, stateProvince, countryCode, datasetKey, institutionCode, basisOfRecord, genus, family, order_, class, phylum, kingdom, taxonRank, recordedBy) VALUES
('CAN:001', 'Gavia immer', 2481944, 45.4231, -75.6825, '2023-05-15', 'Ontario', 'CA', 'DS-01', 'CMMN', 'HUMAN_OBSERVATION', 'Gavia', 'Gaviidae', 'Gaviiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'John Doe'),
('CAN:002', 'Ardea herodias', 2480940, 49.2827, -123.1207, '2023-06-10', 'British Columbia', 'CA', 'DS-01', 'RBCM', 'HUMAN_OBSERVATION', 'Ardea', 'Ardeidae', 'Pelecaniformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Jane Smith'),
('CAN:003', 'Haliaeetus leucocephalus', 2480456, 51.0447, -114.0719, '2023-07-20', 'Alberta', 'CA', 'DS-01', 'UAM', 'HUMAN_OBSERVATION', 'Haliaeetus', 'Accipitridae', 'Accipitriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Bob White'),
('CAN:004', 'Buteo jamaicensis', 2480537, 52.1332, -106.6700, '2023-08-05', 'Saskatchewan', 'CA', 'DS-01', 'USAS', 'HUMAN_OBSERVATION', 'Buteo', 'Accipitridae', 'Accipitriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Alice Green'),
('CAN:005', 'Grus canadensis', 2474940, 49.8951, -97.1384, '2023-09-12', 'Manitoba', 'CA', 'DS-01', 'UMS', 'HUMAN_OBSERVATION', 'Grus', 'Gruidae', 'Gruiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Charlie Brown'),
('CAN:006', 'Charadrius vociferus', 2480287, 43.6532, -79.3832, '2023-04-18', 'Ontario', 'CA', 'DS-02', 'ROM', 'HUMAN_OBSERVATION', 'Charadrius', 'Charadriidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'David Black'),
('CAN:007', 'Larus argentatus', 2481135, 47.5615, -52.7126, '2023-03-22', 'Newfoundland and Labrador', 'CA', 'DS-02', 'MUN', 'HUMAN_OBSERVATION', 'Larus', 'Laridae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Eve Blue'),
('CAN:008', 'Bubo virginianus', 2481140, 44.6488, -63.5752, '2023-02-14', 'Nova Scotia', 'CA', 'DS-02', 'NSM', 'HUMAN_OBSERVATION', 'Bubo', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Frank Red'),
('CAN:009', 'Megaceryle alcyon', 2475475, 45.9636, -66.6431, '2023-05-30', 'New Brunswick', 'CA', 'DS-02', 'NBM', 'HUMAN_OBSERVATION', 'Megaceryle', 'Alcedinidae', 'Coraciiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Grace Grey'),
('CAN:010', 'Dryocopus pileatus', 2478440, 46.2382, -63.1311, '2023-06-25', 'Prince Edward Island', 'CA', 'DS-02', 'PEIBO', 'HUMAN_OBSERVATION', 'Dryocopus', 'Picidae', 'Piciformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Hank Silver'),
('CAN:011', 'Falco peregrinus', 2480454, 62.4540, -114.3718, '2023-07-15', 'Northwest Territories', 'CA', 'DS-03', 'ENR', 'HUMAN_OBSERVATION', 'Falco', 'Falconidae', 'Falconiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Ivy Gold'),
('CAN:012', 'Corvus corax', 2480477, 63.7467, -68.5170, '2023-08-20', 'Nunavut', 'CA', 'DS-03', 'NUN', 'HUMAN_OBSERVATION', 'Corvus', 'Corvidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Jack Stone'),
('CAN:013', 'Perisoreus canadensis', 2482470, 60.7212, -135.0568, '2023-09-05', 'Yukon', 'CA', 'DS-03', 'YUK', 'HUMAN_OBSERVATION', 'Perisoreus', 'Corvidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Kelly Wood'),
('CAN:014', 'Poecile atricapillus', 2480445, 45.5017, -73.5673, '2023-10-12', 'Quebec', 'CA', 'DS-03', 'MCQ', 'HUMAN_OBSERVATION', 'Poecile', 'Paridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Leo Glass'),
('CAN:015', 'Sitta canadensis', 2484880, 48.4284, -123.3656, '2023-11-01', 'British Columbia', 'CA', 'DS-03', 'VIC', 'HUMAN_OBSERVATION', 'Sitta', 'Sittidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Mary Moon'),
('CAN:016', 'Turdus migratorius', 2480447, 43.2557, -79.8711, '2023-04-05', 'Ontario', 'CA', 'DS-01', 'HAM', 'HUMAN_OBSERVATION', 'Turdus', 'Turdidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Nathan Field'),
('CAN:017', 'Bombycilla cedrorum', 2473460, 42.9849, -81.2453, '2023-06-18', 'Ontario', 'CA', 'DS-01', 'LON', 'HUMAN_OBSERVATION', 'Bombycilla', 'Bombycillidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Olivia Park'),
('CAN:018', 'Setophaga petechia', 2480452, 45.4111, -75.6981, '2023-05-22', 'Ontario', 'CA', 'DS-01', 'OTT', 'HUMAN_OBSERVATION', 'Setophaga', 'Parulidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Paul River'),
('CAN:019', 'Melospiza melodia', 2490380, 49.2463, -123.1162, '2023-03-30', 'British Columbia', 'CA', 'DS-01', 'VAN', 'HUMAN_OBSERVATION', 'Melospiza', 'Passerellidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Quincy Hill'),
('CAN:020', 'Cardinalis cardinalis', 2480098, 43.6611, -79.3900, '2023-12-25', 'Ontario', 'CA', 'DS-01', 'TOR', 'HUMAN_OBSERVATION', 'Cardinalis', 'Cardinalidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Rose Garden'),
('CAN:021', 'Zonotrichia albicollis', 2492040, 46.8139, -71.2081, '2023-05-08', 'Quebec', 'CA', 'DS-02', 'QBC', 'HUMAN_OBSERVATION', 'Zonotrichia', 'Passerellidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Sam Lake'),
('CAN:022', 'Junco hyemalis', 2492010, 53.5461, -113.4938, '2023-10-15', 'Alberta', 'CA', 'DS-02', 'EDM', 'HUMAN_OBSERVATION', 'Junco', 'Passerellidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Tina Trail'),
('CAN:023', 'Agelaius phoeniceus', 2484040, 51.0486, -114.0708, '2023-04-22', 'Alberta', 'CA', 'DS-02', 'CAL', 'HUMAN_OBSERVATION', 'Agelaius', 'Icteridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Uma Valley'),
('CAN:024', 'Sturnella magna', 2484250, 44.3894, -79.6903, '2023-06-02', 'Ontario', 'CA', 'DS-02', 'BAR', 'HUMAN_OBSERVATION', 'Sturnella', 'Icteridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Victor Farm'),
('CAN:025', 'Quiscalus quiscula', 2484140, 45.3125, -75.9224, '2023-05-12', 'Ontario', 'CA', 'DS-02', 'KAN', 'HUMAN_OBSERVATION', 'Quiscalus', 'Icteridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Wendy Marsh'),
('CAN:026', 'Molothrus ater', 2484210, 43.2500, -79.9167, '2023-06-20', 'Ontario', 'CA', 'DS-02', 'HML', 'HUMAN_OBSERVATION', 'Molothrus', 'Icteridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Xavier Wood'),
('CAN:027', 'Icterus galbula', 2484110, 42.9833, -81.2333, '2023-05-28', 'Ontario', 'CA', 'DS-02', 'LDN', 'HUMAN_OBSERVATION', 'Icterus', 'Icteridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Yara Tree'),
('CAN:028', 'Haemorhous mexicanus', 2471440, 43.4500, -80.4833, '2023-07-10', 'Ontario', 'CA', 'DS-02', 'KIT', 'HUMAN_OBSERVATION', 'Haemorhous', 'Fringillidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Zane Sky'),
('CAN:029', 'Spinus tristis', 2471340, 45.3833, -75.7167, '2023-08-14', 'Ontario', 'CA', 'DS-02', 'CAR', 'HUMAN_OBSERVATION', 'Spinus', 'Fringillidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Amy Leaf'),
('CAN:030', 'Passer domesticus', 2480467, 49.8833, -97.1667, '2023-09-22', 'Manitoba', 'CA', 'DS-03', 'WPG', 'HUMAN_OBSERVATION', 'Passer', 'Passeridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Ben City'),
('CAN:031', 'Columba livia', 2495440, 45.5000, -73.6000, '2023-10-30', 'Quebec', 'CA', 'DS-03', 'MTL', 'HUMAN_OBSERVATION', 'Columba', 'Columbidae', 'Columbiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Cathy Roof'),
('CAN:032', 'Zenaida macroura', 2495410, 44.6500, -63.6000, '2023-11-15', 'Nova Scotia', 'CA', 'DS-03', 'HLX', 'HUMAN_OBSERVATION', 'Zenaida', 'Columbidae', 'Columbiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Dan Branch'),
('CAN:033', 'Streptopelia decaocto', 2495415, 49.2500, -123.1000, '2023-12-05', 'British Columbia', 'CA', 'DS-03', 'BCV', 'HUMAN_OBSERVATION', 'Streptopelia', 'Columbidae', 'Columbiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Eric Lane'),
('CAN:034', 'Chaetura pelagica', 2476440, 45.4000, -75.7000, '2023-06-30', 'Ontario', 'CA', 'DS-03', 'OTT-C', 'HUMAN_OBSERVATION', 'Chaetura', 'Apodidae', 'Caprimulgiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Finn Chimney'),
('CAN:035', 'Archilochus colubris', 2476140, 43.7000, -79.4000, '2023-07-25', 'Ontario', 'CA', 'DS-03', 'TOR-H', 'HUMAN_OBSERVATION', 'Archilochus', 'Trochilidae', 'Caprimulgiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Gina Flower'),
('CAN:036', 'Rallus limicola', 2474945, 42.9000, -81.3000, '2023-05-18', 'Ontario', 'CA', 'DS-03', 'LDN-M', 'HUMAN_OBSERVATION', 'Rallus', 'Rallidae', 'Gruiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Harry Reed'),
('CAN:037', 'Gallinago delicata', 2481440, 44.0000, -79.5000, '2023-04-12', 'Ontario', 'CA', 'DS-01', 'BAR-S', 'HUMAN_OBSERVATION', 'Gallinago', 'Scolopacidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Ian Bog'),
('CAN:038', 'Actitis macularius', 2481410, 45.6000, -73.4000, '2023-06-08', 'Quebec', 'CA', 'DS-01', 'MTL-R', 'HUMAN_OBSERVATION', 'Actitis', 'Scolopacidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Jill Shore'),
('CAN:039', 'Tringa melanoleuca', 2481340, 46.5000, -63.5000, '2023-05-05', 'Prince Edward Island', 'CA', 'DS-01', 'PEI-W', 'HUMAN_OBSERVATION', 'Tringa', 'Scolopacidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Ken Mud'),
('CAN:040', 'Phalaropus lobatus', 2481310, 64.0000, -114.0000, '2023-08-10', 'Northwest Territories', 'CA', 'DS-01', 'YK-L', 'HUMAN_OBSERVATION', 'Phalaropus', 'Scolopacidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Lois Pond'),
('CAN:041', 'Uria aalge', 2481305, 47.6000, -52.6000, '2023-07-01', 'Newfoundland and Labrador', 'CA', 'DS-02', 'STJ-C', 'HUMAN_OBSERVATION', 'Uria', 'Alcidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Mark Cliff'),
('CAN:042', 'Cepphus grylle', 2481240, 48.0000, -66.0000, '2023-06-12', 'New Brunswick', 'CA', 'DS-02', 'NB-C', 'HUMAN_OBSERVATION', 'Cepphus', 'Alcidae', 'Charadriiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Nina Sea'),
('CAN:043', 'Morus bassanus', 2481210, 49.0000, -64.0000, '2023-05-25', 'Quebec', 'CA', 'DS-02', 'GASP', 'HUMAN_OBSERVATION', 'Morus', 'Sulidae', 'Suliformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Oscar Cape'),
('CAN:044', 'Phalacrocorax auritus', 2481110, 44.0000, -77.0000, '2023-08-01', 'Ontario', 'CA', 'DS-02', 'PEC', 'HUMAN_OBSERVATION', 'Phalacrocorax', 'Phalacrocoracidae', 'Suliformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Pia Pier'),
('CAN:045', 'Botaurus lentiginosus', 2480440, 43.0000, -81.0000, '2023-06-15', 'Ontario', 'CA', 'DS-03', 'LON-W', 'HUMAN_OBSERVATION', 'Botaurus', 'Ardeidae', 'Pelecaniformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Quinn Marsh'),
('CAN:046', 'Cathartes aura', 2481445, 42.0000, -82.0000, '2023-09-10', 'Ontario', 'CA', 'DS-03', 'PT-P', 'HUMAN_OBSERVATION', 'Cathartes', 'Cathartidae', 'Cathartiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Rick Soar'),
('CAN:047', 'Pandion haliaetus', 2480410, 45.0000, -78.0000, '2023-07-05', 'Ontario', 'CA', 'DS-03', 'HAL-L', 'HUMAN_OBSERVATION', 'Pandion', 'Pandionidae', 'Accipitriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Sue Fish'),
('CAN:048', 'Accipiter striatus', 2480405, 46.0000, -79.0000, '2023-10-20', 'Ontario', 'CA', 'DS-03', 'ALG-P', 'HUMAN_OBSERVATION', 'Accipiter', 'Accipitridae', 'Accipitriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Tom Hawk'),
('CAN:049', 'Megascops asio', 2497440, 43.5000, -80.5000, '2023-11-25', 'Ontario', 'CA', 'DS-01', 'KW-O', 'HUMAN_OBSERVATION', 'Megascops', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Uly Night'),
('CAN:050', 'Surnia ulula', 2497410, 54.0000, -110.0000, '2023-12-30', 'Alberta', 'CA', 'DS-01', 'EDM-W', 'HUMAN_OBSERVATION', 'Surnia', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Val Owl'),
('CAN:051', 'Nyctea scandiaca', 2480449, 45.2000, -75.5000, '2023-01-10', 'Ontario', 'CA', 'DS-01', 'OTT-S', 'HUMAN_OBSERVATION', 'Bubo', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Will Snow'),
('CAN:052', 'Aegolius acadicus', 2497405, 44.5000, -80.0000, '2023-02-20', 'Ontario', 'CA', 'DS-01', 'BAR-N', 'HUMAN_OBSERVATION', 'Aegolius', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Xena Saw'),
('US:001', 'Passer domesticus', 2480467, 40.7128, -74.0060, '2023-05-10', 'New York', 'US', 'US-DS', 'AMNH', 'HUMAN_OBSERVATION', 'Passer', 'Passeridae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Sam Clark'),
('INV:001', 'Corvus corax', 2480477, 55.1234, -118.5678, '2099-01-01', 'Alberta', 'CA', 'INV-DS', 'UAM', 'HUMAN_OBSERVATION', 'Corvus', 'Corvidae', 'Passeriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Tom Future'),
('INV:002', 'Bubo scandiacus', 2480449, NULL, -94.1651, '2023-12-05', 'Manitoba', 'CA', 'INV-DS', 'UMS', 'HUMAN_OBSERVATION', 'Bubo', 'Strigidae', 'Strigiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Null Lat'),
('INV:003', 'Anas platyrhynchos', 2480443, 95.5017, -73.5673, '2023-02-28', 'Quebec', 'CA', 'INV-DS', 'MCQ', 'HUMAN_OBSERVATION', 'Anas', 'Anatidae', 'Anseriformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Extreme Lat');

INSERT INTO dbo.gbif_staging (occurrenceID, scientificName, speciesKey, decimalLatitude, decimalLongitude, eventDate, year, month, day, stateProvince, countryCode, datasetKey, institutionCode, basisOfRecord, genus, family, order_, class, phylum, kingdom, taxonRank, recordedBy) VALUES
('CAN:053', 'Falco peregrinus', 2480454, 44.0582, -79.4872, NULL, 2023, NULL, NULL, 'Ontario', 'CA', 'DS-01', 'MNR', 'HUMAN_OBSERVATION', 'Falco', 'Falconidae', 'Falconiformes', 'Aves', 'Chordata', 'Animalia', 'SPECIES', 'Year Only Date');

SELECT 'Total staging rows: ' + CAST(COUNT(*) AS VARCHAR(10)) AS Status FROM dbo.gbif_staging;
SELECT 'Valid Canadian: ' + CAST(COUNT(*) AS VARCHAR(10)) AS Status FROM dbo.gbif_staging WHERE countryCode = 'CA' AND decimalLatitude BETWEEN -90 AND 90 AND decimalLongitude BETWEEN -180 AND 180 AND (COALESCE(TRY_CAST(eventDate AS DATE), TRY_CAST(verbatimEventDate AS DATE)) IS NOT NULL OR year IS NOT NULL) AND (COALESCE(TRY_CAST(eventDate AS DATE), TRY_CAST(verbatimEventDate AS DATE)) <= CAST(GETDATE() AS DATE) OR (TRY_CAST(eventDate AS DATE) IS NULL AND TRY_CAST(verbatimEventDate AS DATE) IS NULL AND year <= YEAR(GETDATE())));
SELECT 'Mock GBIF staging data created.' AS Result;
