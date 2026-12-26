from backend.main import Report, Commitment, Update, filter_commitments

def test_decision_and_progress_guard():
    progress='I have completed the login page redesign.'
    r=Report(commitments=[Commitment(task='Complete login page redesign',owner='Priya',evidence=progress), Commitment(task='Enable daily database backups',evidence='We have decided to enable daily database backups.'), Commitment(task='Configure automated backups',owner='Kiran',deadline='December 31, 2026',evidence='I will configure automated backups by December 31, 2026.'), Commitment(task='Conduct accessibility audit',evidence='We must conduct a final accessibility audit.')], decisions=['We have decided to enable daily database backups.'],risks=[],questions=[],updates=[Update(task_id=15,status='completed',evidence=progress)])
    assert [x.task for x in filter_commitments(r,[{'id':15,'task':'Complete login page redesign'}])] == ['Configure automated backups','Conduct accessibility audit']
