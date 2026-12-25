import sys
from pathlib import Path
import unittest
from unittest.mock import Mock, patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
sys.path.insert(0,str(ROOT/"backend"))
from services.disease_localization_service import matching_class_names
from services.scan_service import search_scan_history
from models import scan_model


class LocalizedScanSearchTests(unittest.TestCase):
    def test_sinhala_crop(self):
        self.assertEqual(set(matching_class_names("අර්තාපල්")), {
            "Potato___Early_blight", "Potato___Late_blight", "Potato___healthy"
        })

    def test_sinhala_disease(self):
        self.assertEqual(set(matching_class_names("මුල් අංගමාරය")), {
            "Potato___Early_blight", "Tomato___Early_blight"
        })

    def test_tamil_crop_and_disease(self):
        self.assertEqual(matching_class_names("உருளைக்கிழங்கு ஆரம்ப"), [
            "Potato___Early_blight"
        ])

    def test_unknown_query(self):
        self.assertEqual(matching_class_names("නොදන්නා නාමයක්"), [])

    def test_scan_service_passes_canonical_labels(self):
        with patch.object(scan_model,"search_scans_by_user",return_value=([],0)) as query:
            result=search_scan_history(1,"අර්තාපල්")
            self.assertTrue(result["success"])
            self.assertEqual(set(query.call_args.kwargs["localized_labels"]),{
                "Potato___Early_blight","Potato___Late_blight","Potato___healthy"
            })

    def test_localized_sql_preserves_owner_and_status(self):
        connection=Mock()
        cursor=connection.cursor.return_value
        cursor.fetchone.return_value={"total":0}
        cursor.fetchall.return_value=[]
        with patch.object(scan_model,"get_connection",return_value=connection):
            scan_model.search_scans_by_user(
                7,"අර්තාපල්","disease",1,20,
                ["Potato___healthy"],["Potato___Early_blight"],
                localized_labels=["Potato___Early_blight","unknown"]
            )
        # This test executes no real SQL: inspect the bound query and parameters.
        for call in cursor.execute.call_args_list:
            sql, params=call.args
            self.assertIn("user_id = %s",sql)
            self.assertIn("CAST(disease_name AS BINARY) IN",sql)
            self.assertIn(" OR CAST(disease_name AS BINARY) IN",sql)
            self.assertEqual(params[0],7)
            self.assertIn("Potato___Early_blight".encode(),params)
            self.assertNotIn("unknown",sql)
            self.assertNotIn(b"unknown",params)
            self.assertNotIn("අර්තාපල්",sql)


if __name__=="__main__":
    unittest.main(verbosity=2)
