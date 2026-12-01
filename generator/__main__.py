#!/usr/bin/env python3
"""
Synthetic data generator for ArcKit Core Benefits Eligibility Platform.

Implements the schema and injected cases from domain.md exactly.
Deterministic with --seed for identical output across machines.
"""

import argparse
import json
import hashlib
import random
from datetime import datetime, timedelta
from pathlib import Path
from typing import List, Dict, Any
from faker import Faker
import pandas as pd


class BenefitsDataGenerator:
    """Generates synthetic benefits eligibility determination data."""

    PROGRAM_CODES = ["UNEMP", "FAMILY", "DISABILITY", "PENSION", "HOUSING"]
    AI_RECOMMENDATIONS = ["APPROVE", "REJECT", "ESCALATE"]
    POLICY_DECISIONS = ["APPROVE", "REJECT", "ESCALATE"]
    FINAL_DECISIONS = ["APPROVE", "REJECT", "ESCALATE"]
    UAE_SMART_DATA_CLASSES = ["Open", "Confidential", "Sensitive", "Secret"]

    # Anomaly injection rates (per 10,000 records)
    ANOMALY_RATES = {
        "AI_POLICY_DISAGREE": 0.05,      # 5%
        "LOW_CONFIDENCE": 0.08,          # 8%
        "DISABILITY_ESCALATE": 0.02,     # 2%
        "MISSING_CONSENT": 0.01,         # 1%
        "MODEL_DRIFT": 0.03,             # 3%
    }

    def __init__(self, seed: int = 42):
        self.seed = seed
        self._rng = random.Random(seed)
        self._faker = Faker()
        self._faker.seed_instance(seed)
        self.determination_counter = 0

    def _hash_emirates_id(self, emirates_id: str) -> str:
        """Hash Emirates ID with SHA-256 + salt (deterministic)."""
        salt = "arckit-core-salt-2026"
        return hashlib.sha256((salt + emirates_id).encode()).hexdigest()[:32]

    def _generate_citizen_id(self) -> str:
        """Generate a fake but realistic Emirates ID and return its hash."""
        # Emirates ID format: 784-YYYY-NNNNNNN-C
        year = self._rng.randint(1950, 2010)
        serial = self._rng.randint(1000000, 9999999)
        check = self._rng.randint(0, 9)
        emirates_id = f"784-{year}-{serial:07d}-{check}"
        return self._hash_emirates_id(emirates_id)

    def _generate_case_officer_id(self) -> str:
        """Generate hashed case officer ID."""
        officer_id = f"OFF-{self._rng.randint(1000, 9999)}"
        return hashlib.sha256(("arckit-officer-salt-" + officer_id).encode()).hexdigest()[:24]

    def _should_inject_anomaly(self, anomaly_type: str) -> bool:
        """Deterministically decide if anomaly should be injected."""
        rate = self.ANOMALY_RATES[anomaly_type]
        return self._rng.random() < rate


    def generate_record(self, index: int) -> Dict[str, Any]:
        """Generate a single determination record."""
        self.determination_counter += 1

        # Base timestamps
        base_date = datetime(2026, 1, 1)
        days_offset = self._rng.randint(0, 365)
        determined_at = base_date + timedelta(days=days_offset, hours=self._rng.randint(0, 23), minutes=self._rng.randint(0, 59))

        # Core identifiers
        determination_id = f"DET-{self.determination_counter:06d}"
        application_id = f"APP-{self._rng.randint(100000, 999999):06d}"
        citizen_id = self._generate_citizen_id()

        # Program and classification
        program_code = self._rng.choice(self.PROGRAM_CODES)
        citizen_classification = "Sensitive"  # All PII is Sensitive per domain.md

        # AI recommendation and confidence
        ai_recommendation = self._rng.choice(self.AI_RECOMMENDATIONS)
        ai_confidence = round(self._rng.uniform(0.5, 0.99), 2)

        # Policy decision (deterministic rules)
        policy_decision = self._rng.choice(self.POLICY_DECISIONS)

        # Inject anomalies
        if self._should_inject_anomaly("AI_POLICY_DISAGREE"):
            # Force disagreement
            ai_recommendation = "APPROVE" if policy_decision == "REJECT" else "REJECT"

        if self._should_inject_anomaly("LOW_CONFIDENCE"):
            ai_confidence = round(self._rng.uniform(0.3, 0.69), 2)

        if self._should_inject_anomaly("DISABILITY_ESCALATE"):
            program_code = "DISABILITY"

        if self._should_inject_anomaly("MODEL_DRIFT"):
            ai_confidence = round(self._rng.uniform(0.4, 0.7), 2)

        # Final decision logic
        if program_code == "DISABILITY":
            final_decision = "ESCALATE"
            case_officer_id = self._generate_case_officer_id()
        elif ai_recommendation == policy_decision and ai_confidence >= 0.92 and ai_recommendation in ("APPROVE", "REJECT"):
            final_decision = ai_recommendation
            case_officer_id = None
        elif ai_recommendation == policy_decision and ai_confidence >= 0.95 and ai_recommendation == "REJECT":
            final_decision = "REJECT"
            case_officer_id = None
        else:
            final_decision = "ESCALATE"
            case_officer_id = self._generate_case_officer_id()

        # Rationale
        rationales = {
            "APPROVE": "Eligibility criteria met; AI confidence high; policy rules satisfied",
            "REJECT": "Eligibility criteria not met; income exceeds threshold",
            "ESCALATE": "Requires human review: AI confidence below threshold or policy disagreement"
        }
        decision_rationale = rationales[final_decision]

        # Feature vector hash (deterministic from inputs)
        feature_vector = f"{citizen_id}|{program_code}|{ai_recommendation}|{policy_decision}"
        feature_vector_hash = hashlib.sha256(feature_vector.encode()).hexdigest()[:32]

        # Versions
        model_version = "v2.3.1"
        rules_version = "v1.4.0"

        # Timestamps
        appeal_deadline = determined_at + timedelta(days=30)

        # Consent and UAE Pass
        data_sharing_consent = not self._should_inject_anomaly("MISSING_CONSENT")
        uae_pass_verified = True  # Always verified for this dataset

        return {
            "determination_id": determination_id,
            "application_id": application_id,
            "citizen_id": citizen_id,
            "citizen_classification": citizen_classification,
            "program_code": program_code,
            "ai_recommendation": ai_recommendation,
            "ai_confidence": ai_confidence,
            "policy_decision": policy_decision,
            "final_decision": final_decision,
            "decision_rationale": decision_rationale,
            "feature_vector_hash": feature_vector_hash,
            "model_version": model_version,
            "rules_version": rules_version,
            "case_officer_id": case_officer_id,
            "determined_at": determined_at.isoformat() + "Z",
            "appeal_deadline": appeal_deadline.isoformat() + "Z",
            "data_sharing_consent": data_sharing_consent,
            "uae_pass_verified": uae_pass_verified,
        }

    def generate_batch(self, count: int) -> List[Dict[str, Any]]:
        """Generate a batch of records."""
        return [self.generate_record(i) for i in range(count)]

    def generate_eval_set(self, count: int) -> List[Dict[str, Any]]:
        """Generate evaluation set with ground truth."""
        records = self.generate_batch(count)
        # Add ground truth (human-adjudicated final decision)
        for record in records:
            # Ground truth: for ESCALATE cases, human decides based on policy
            if record["final_decision"] == "ESCALATE":
                record["ground_truth"] = record["policy_decision"]
            else:
                record["ground_truth"] = record["final_decision"]
        return records


def write_parquet(records: List[Dict[str, Any]], output_path: Path):
    """Write records to Parquet file."""
    df = pd.DataFrame(records)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    df.to_parquet(output_path, index=False)
    print(f"Wrote {len(records)} records to {output_path}")


def write_json(records: List[Dict[str, Any]], output_path: Path):
    """Write records to JSON Lines file."""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "w") as f:
        for record in records:
            f.write(json.dumps(record) + "\n")
    print(f"Wrote {len(records)} records to {output_path}")


def main():
    parser = argparse.ArgumentParser(description="Generate synthetic benefits eligibility data")
    parser.add_argument("--seed", type=int, default=42, help="Random seed for deterministic output")
    parser.add_argument("--mode", choices=["batch", "stream", "eval"], default="batch",
                       help="Generation mode: batch file, live stream, or eval set")
    parser.add_argument("--count", type=int, default=10000, help="Number of records to generate")
    parser.add_argument("--output-dir", type=str, default="data", help="Output directory")
    args = parser.parse_args()

    generator = BenefitsDataGenerator(seed=args.seed)
    output_dir = Path(args.output_dir)

    if args.mode == "batch":
        records = generator.generate_batch(args.count)
        write_parquet(records, output_dir / "determinations.parquet")

    elif args.mode == "eval":
        records = generator.generate_eval_set(args.count)
        write_parquet(records, output_dir / "eval-set.parquet")
        # Also write ground truth separately
        ground_truth = [{"determination_id": r["determination_id"], "ground_truth": r["ground_truth"]} for r in records]
        write_parquet(ground_truth, output_dir / "eval-ground-truth.parquet")

    elif args.mode == "stream":
        # For streaming, write to JSON Lines (simulating Kafka producer input)
        records = generator.generate_batch(args.count)
        write_json(records, output_dir / "determinations-stream.jsonl")

    print(f"Generation complete. Mode: {args.mode}, Count: {args.count}, Seed: {args.seed}")


if __name__ == "__main__":
    main()