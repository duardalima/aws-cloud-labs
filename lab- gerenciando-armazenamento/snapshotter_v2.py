#!/usr/bin/env python3
"""Cria snapshots dos volumes EBS da conta e mantém apenas os 2 mais recentes."""
import boto3

KEEP = 2

ec2 = boto3.client("ec2")


def main():
    volumes = ec2.describe_volumes()["Volumes"]

    for volume in volumes:
        volume_id = volume["VolumeId"]

        # Gera um novo snapshot do volume
        ec2.create_snapshot(VolumeId=volume_id, Description="snapshotter_v2")

        # Lista, ordena por data (mais novo primeiro) e remove o excedente
        snapshots = ec2.describe_snapshots(
            OwnerIds=["self"],
            Filters=[{"Name": "volume-id", "Values": [volume_id]}],
        )["Snapshots"]
        snapshots.sort(key=lambda s: s["StartTime"], reverse=True)

        for snap in snapshots[KEEP:]:
            print(f"Excluindo snapshot {snap['SnapshotId']}")
            ec2.delete_snapshot(SnapshotId=snap["SnapshotId"])


if __name__ == "__main__":
    main()
