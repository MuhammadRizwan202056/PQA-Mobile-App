import '../models/hospital.dart';
import '../models/user_profile.dart';

class MockSeed {
  static List<Hospital> hospitals() => const [
        
        Hospital(
    id: 'Hospital ID : 01',
    name: 'AYESHA GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 02',
    name: 'CREEK GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 03',
    name: 'DR. ZIAUDDIN HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 04',
    name: 'DOW UNIVERSITY HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 05',
    name: 'FRIENDS MEDICAL STORE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 06',
    name: 'HILL PARK GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 07',
    name: 'KARACHI ADVENTIST HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 08',
    name: 'KHARADAR GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 09',
    name: 'N.I.C.V.D',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 10',
    name: 'LIAQUAT NATIONAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 11',
    name: "DR. ESSA'S LABORATORY",
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 12',
    name: 'KARACHI LABORATORY DIAGNOSTIC CENTER',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 13',
    name: 'SINDH LAB',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 14',
    name: 'DR.KHALID AHMED KHALIL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 15',
    name: 'RAZIA MEDICAL COMPLEX',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 16',
    name: 'DR SHAREEF HASHMANI EYE HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 17',
    name: 'PATEL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 18',
    name: 'P.S KHATWANI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 19',
    name: 'M.C BHAJWANI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 20',
    name: 'DR IMTIAZ LONE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 21',
    name: 'TABBA HEART INSTITUTE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 22',
    name: 'DR ZAMAN SHAIKH',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 23',
    name: 'INFINITY EYE CARE CENTRE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 24',
    name: 'DR SHARF ALI SHAH',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 25',
    name: 'DR.SHAMS UL ARFEEN',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 26',
    name: 'DR SHAMS UL ARFEEN',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 27',
    name: 'DAR UL SHIFA GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 28',
    name: 'SAIFEE HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 29',
    name: 'DR.BASHIR DHARAJ',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 30',
    name: 'DR DASRAT KUMAR RATHI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 31',
    name: 'AL-TAMASH HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 32',
    name: 'OMI HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 33',
    name: 'MURSHID HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 34',
    name: 'ATIA GENERAL HOSPITAL MALIR',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 35',
    name: 'DAR UL SEHAT HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 36',
    name: 'DR ZIA UDDIN HOSPITAL (KEEMARI)',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 37',
    name: 'ADVANCE LAB',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 38',
    name: 'MAMJI HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 39',
    name: 'NCCI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 40',
    name: 'AL-KHIDMAT WELFARE SOCIETY',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 41',
    name: 'PATEL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 42',
    name: 'P.S KHATWANI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 43',
    name: 'M.C BHAJWANI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 44',
    name: 'DR IMTIAZ LONE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 45',
    name: 'TABBA HEART INSTITUTE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 46',
    name: 'DR ZAMAN SHAIKH',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 47',
    name: 'ESSA LAB',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 48',
    name: 'INFINITY EYE CARE CENTRE',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 49',
    name: 'DR SHARF ALI SHAH',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 50',
    name: 'DR WAZEER SHAIKH',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 51',
    name: 'DR AYAZ JATOI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 52',
    name: 'DR.SHAMS UL ARFEEN',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 53',
    name: 'DR FARIDA QURESHI',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 54',
    name: 'DR SHAMS UL ARFEEN',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 55',
    name: 'DAR UL SHIFA GENERAL HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
  Hospital(
    id: 'Hospital ID : 56',
    name: 'SAIFEE HOSPITAL',
    city: 'Karachi',
    specialists: [
      'Cardiologist', 'Orthopedic', 'Dermatologist', 'General Physician', 
      'Dental Surgeon', 'General Surgeon', 'Eye Specialist', 'Endocrinologist', 
      'Gastroenterologist', 'Gynecologist/Obstetrician', 'Hematologist', 
      'Nephrologist', 'Neurologist', 'Oncologist', 'Ophthalmologist', 
      'Orthopedic Surgeon', 'Otolaryngologist (ENT)', 'Pediatrician', 
      'Pulmonologist', 'Psychiatrist', 'Rheumatologist', 'Urologist'
    ],
  ),
      ];

  static List<UserProfile> employees() => const [
        UserProfile(
          id: 'e1',
          name: 'Muhammad Rizwan',
          email: 'muhammadrizwan@pqa.app',
          password: '123456',
          role: UserRole.employee,
          phone: '03001234567',
          retiredEmployee: true,
        ),
      ];

  static List<UserProfile> doctors() => const [
        UserProfile(
          id: 'd1',
          name: 'Dr. Muhammad Rizwan',
          email: 'doctormuhammadrizwan@pqa.app',
          password: '123456',
          role: UserRole.doctor,
          phone: '03007654321',
          specialist: 'Cardiologist',
          hospitalId: 'h1',
          startHour: 8,
          endHour: 17,
        ),
        UserProfile(
          id: 'd2',
          name: 'Dr. Hina Khan',
          email: 'hina@pqa.app',
          password: '123456',
          role: UserRole.doctor,
          phone: '03002223333',
          specialist: 'Orthopedic',
          hospitalId: 'h1',
          startHour: 8,
          endHour: 17,
        ),
        UserProfile(
          id: 'd3',
          name: 'Dr. Ali Raza',
          email: 'ali@pqa.app',
          password: '123456',
          role: UserRole.doctor,
          phone: '03009998888',
          specialist: 'Neurologist',
          hospitalId: 'h2',
          startHour: 8,
          endHour: 17,
        ),
      ];
}
