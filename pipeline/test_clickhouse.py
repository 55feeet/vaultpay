from syncers.checkpoint import CheckpointRepository

repo = CheckpointRepository()

print(repo.get("pg1_transactions"))