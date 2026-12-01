#!/usr/bin/env python3
"""
Unit tests for ArcKit Core Lab data generator.
Run with: make test (or pytest tests/ -v)
"""

import pytest
import pandas as pd
from generator import BenefitsDataGenerator


class TestBenefitsDataGenerator:
    """Tests for the synthetic data generator."""

    @pytest.fixture
    def generator(self):
        return BenefitsDataGenerator(seed=42)

    def test_deterministic_generation(self, generator):
        """Same seed produces identical output."""
        gen1 = BenefitsDataGenerator(seed=42)
        gen2 = BenefitsDataGenerator(seed=42)

        rec1 = gen1.generate_record(0)
        rec2 = gen2.generate_record(0)

        assert rec1 == rec2

    def test_different_seeds_produce_different_output(self, generator):
        """Different seeds produce different output."""
        gen1 = BenefitsDataGenerator(seed=42)
        gen2 = BenefitsDataGenerator(seed=99)

        rec1 = gen1.generate_record(0)
        rec2 = gen2.generate_record(0)

        assert rec1 != rec2

    def test_record_structure(self, generator):
        """Generated record has all required fields."""
        record = generator.generate_record(0)

        required_fields = [
            "determination_id", "application_id", "citizen_id",
            "citizen_classification", "program_code",
            "ai_recommendation", "ai_confidence", "policy_decision",
            "final_decision", "decision_rationale", "feature_vector_hash",
            "model_version", "rules_version", "case_officer_id",
            "determined_at", "appeal_deadline", "data_sharing_consent",
            "uae_pass_verified"
        ]

        for field in required_fields:
            assert field in record, f"Missing field: {field}"

    def test_program_codes_valid(self, generator):
        """Program codes are from expected set."""
        valid_codes = {"UNEMP", "FAMILY", "DISABILITY", "PENSION", "HOUSING"}
        record = generator.generate_record(0)
        assert record["program_code"] in valid_codes

    def test_ai_recommendation_valid(self, generator):
        """AI recommendation is from expected set."""
        valid = {"APPROVE", "REJECT", "ESCALATE"}
        record = generator.generate_record(0)
        assert record["ai_recommendation"] in valid

    def test_final_decision_valid(self, generator):
        """Final decision is from expected set."""
        valid = {"APPROVE", "REJECT", "ESCALATE"}
        record = generator.generate_record(0)
        assert record["final_decision"] in valid

    def test_citizen_id_is_hash(self, generator):
        """Citizen ID is a SHA-256 hash (32 hex chars)."""
        record = generator.generate_record(0)
        citizen_id = record["citizen_id"]
        assert len(citizen_id) == 32
        assert all(c in "0123456789abcdef" for c in citizen_id)

    def test_deterministic_citizen_id(self, generator):
        """Same generator produces different citizen IDs each call."""
        ids = [generator.generate_record(i)["citizen_id"] for i in range(10)]
        assert len(set(ids)) == 10  # All unique

    def test_ai_confidence_range(self, generator):
        """AI confidence is in valid range."""
        for _ in range(100):
            record = generator.generate_record(0)
            assert 0.0 <= record["ai_confidence"] <= 1.0

    def test_deterministic_timestamp_format(self, generator):
        """Timestamps are ISO 8601 with Z suffix."""
        record = generator.generate_record(0)
        for field in ["determined_at", "appeal_deadline"]:
            ts = record[field]
            assert ts.endswith("Z")
            # Should be parseable
            pd.Timestamp(ts)

    def test_appeal_deadline_30_days_after(self, generator):
        """Appeal deadline is 30 days after determination."""
        record = generator.generate_record(0)
        determined = pd.Timestamp(record["determined_at"])
        appeal = pd.Timestamp(record["appeal_deadline"])
        diff = appeal - determined
        assert diff.days == 30

    def test_disability_always_escalates(self):
        """DISABILITY program always escalates (when anomaly injected)."""
        # Force seed where disability escalate anomaly triggers
        # We can't easily force this, so test the logic directly
        gen = BenefitsDataGenerator(seed=12345)
        # Generate many records and check disability ones
        disability_records = []
        for _ in range(1000):
            rec = gen.generate_record(0)
            if rec["program_code"] == "DISABILITY":
                disability_records.append(rec)
        # At least some should exist
        if disability_records:
            for rec in disability_records:
                assert rec["final_decision"] == "ESCALATE"
                assert rec["case_officer_id"] is not None

    def test_case_officer_id_for_escalate(self, generator):
        """ESCALATE decisions have case_officer_id, others don't."""
        # Generate enough records to get both cases
        escalate_with_officer = False
        approve_without = False
        reject_without = False

        for _ in range(500):
            rec = generator.generate_record(0)
            if rec["final_decision"] == "ESCALATE":
                assert rec["case_officer_id"] is not None
                assert len(rec["case_officer_id"]) == 24
                escalate_with_officer = True
            elif rec["final_decision"] == "APPROVE":
                assert rec["case_officer_id"] is None
                approve_without = True
            elif rec["final_decision"] == "REJECT":
                assert rec["case_officer_id"] is None
                reject_without = True

        assert escalate_with_officer
        assert approve_without
        assert reject_without

    def test_data_sharing_consent_boolean(self, generator):
        """Data sharing consent is boolean."""
        for _ in range(100):
            rec = generator.generate_record(0)
            assert isinstance(rec["data_sharing_consent"], bool)

    def test_uae_pass_verified_true(self, generator):
        """UAE Pass verified is always true for this dataset."""
        for _ in range(100):
            rec = generator.generate_record(0)
            assert rec["uae_pass_verified"] is True

    def test_model_version_fixed(self, generator):
        """Model version is fixed to v2.3.1."""
        record = generator.generate_record(0)
        assert record["model_version"] == "v2.3.1"

    def test_rules_version_fixed(self, generator):
        """Rules version is fixed to v1.4.0."""
        record = generator.generate_record(0)
        assert record["rules_version"] == "v1.4.0"

    def test_batch_generation(self, generator):
        """Batch generation produces correct count."""
        records = generator.generate_batch(100)
        assert len(records) == 100

    def test_eval_generation_has_ground_truth(self, generator):
        """Eval generation includes ground truth field."""
        records = generator.generate_eval_set(10)
        for rec in records:
            assert "ground_truth" in rec
            assert rec["ground_truth"] in {"APPROVE", "REJECT", "ESCALATE"}

    def test_citizen_classification_sensitive(self, generator):
        """All citizen records classified as Sensitive."""
        record = generator.generate_record(0)
        assert record["citizen_classification"] == "Sensitive"

    def test_feature_vector_hash(self, generator):
        """Feature vector hash is 32-char hex."""
        record = generator.generate_record(0)
        fv_hash = record["feature_vector_hash"]
        assert len(fv_hash) == 32
        assert all(c in "0123456789abcdef" for c in fv_hash)


class TestGeneratorCLI:
    """Tests for the CLI entry point."""

    def test_batch_mode_creates_parquet(self, tmp_path):
        """Batch mode creates Parquet file."""
        import subprocess
        result = subprocess.run([
            "python3", "-m", "generator",
            "--seed", "42",
            "--mode", "batch",
            "--count", "10",
            "--output-dir", str(tmp_path)
        ], capture_output=True, text=True, cwd="/Users/rnrbarbosa/Documents/majlisofai-trainings/arckit-core-lab")

        assert result.returncode == 0
        assert (tmp_path / "determinations.parquet").exists()

        df = pd.read_parquet(tmp_path / "determinations.parquet")
        assert len(df) == 10

    def test_eval_mode_creates_parquet_and_ground_truth(self, tmp_path):
        """Eval mode creates eval set and ground truth."""
        import subprocess
        result = subprocess.run([
            "python3", "-m", "generator",
            "--seed", "42",
            "--mode", "eval",
            "--count", "10",
            "--output-dir", str(tmp_path)
        ], capture_output=True, text=True, cwd="/Users/rnrbarbosa/Documents/majlisofai-trainings/arckit-core-lab")

        assert result.returncode == 0
        assert (tmp_path / "eval-set.parquet").exists()
        assert (tmp_path / "eval-ground-truth.parquet").exists()

        df = pd.read_parquet(tmp_path / "eval-set.parquet")
        gt = pd.read_parquet(tmp_path / "eval-ground-truth.parquet")
        assert len(df) == 10
        assert len(gt) == 10
        assert "ground_truth" in df.columns


if __name__ == "__main__":
    pytest.main([__file__, "-v"])