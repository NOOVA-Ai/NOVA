from app.prompts import parse_exam

def test_parse_ok():
    raw = 'هذا الامتحان: [{"q":"س","options":["1","2","3","4"],"answer":1,"why":"ب"}]'
    assert parse_exam(raw)[0]["answer"] == 1

def test_parse_bad():
    assert parse_exam("لا شيء") is None
    assert parse_exam('[{"q":"س","options":["1"],"answer":9}]') is None
