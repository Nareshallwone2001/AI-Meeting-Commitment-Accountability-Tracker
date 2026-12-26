import os,tempfile
from pathlib import Path
os.environ['TRACKER_DB']=str(Path(tempfile.mkdtemp())/'test.db')
from backend.main import app,extract_file,analyze
from fastapi.testclient import TestClient
client=TestClient(app)
def test_workflow():
    data={'title':'Kickoff','project':'Alpha','meeting_date':'2026-12-07','mode':'demo','notes':'Rahul: I will build API by Friday.\nDecision: Use SQLite.'}
    r=client.post('/api/meetings',data=data); assert r.status_code==200,r.text
    task=client.get('/api/tasks').json()[0]; assert task['owner']=='Rahul' and task['deadline']=='Friday'
    data.update(title='Follow-up',notes=f"Task #{task['id']}: completed")
    assert client.post('/api/meetings',data=data).status_code==200
    assert client.get('/api/tasks').json()[0]['status']=='completed'
    assert len(client.get(f"/api/tasks/{task['id']}/history").json())==2
    assert 'build API' in client.get('/api/export').text

def test_upload():
    r=client.post('/api/meetings',data={'title':'Upload','project':'Beta','meeting_date':'2026-12-07','mode':'demo'},files={'file':('notes.txt',b'Ana: I will write tests.','text/plain')}); assert r.status_code==200,r.text
    assert r.json()['report']['commitments'][0]['owner']=='Ana'

def test_invalid():
    assert client.post('/api/meetings',data={'title':'Empty','meeting_date':'bad'}).status_code==400
    assert client.patch('/api/tasks/1',json={'status':'made_up','evidence':'test'}).status_code==400
