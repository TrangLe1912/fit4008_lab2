"""Integration checks on a disposable SQL Server container; never use a student's DB.

Usage: SQLCMDPASSWORD=<test-container password> python3 tests/sqlserver_smoke.py
Requires Docker container `lab02-sql` with SQL Server 2022 and sqlcmd installed.
These checks exercise setup, empty starters, resets and error detection. They do
not complete the student's A/B1/B2 exercises and do not replace classroom testing.
"""
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
CONTAINER = 'lab02-sql'
PASSWORD = os.environ['SQLCMDPASSWORD']
SQLCMD = '/opt/mssql-tools18/bin/sqlcmd'
if subprocess.run(['docker', 'exec', CONTAINER, 'test', '-x', SQLCMD]).returncode:
    SQLCMD = '/opt/mssql-tools/bin/sqlcmd'

def sql(text):
    proc = subprocess.run(
        ['docker', 'exec', '-i', '-e', f'SQLCMDPASSWORD={PASSWORD}', CONTAINER,
         SQLCMD, '-I', '-S', 'localhost', '-U', 'sa', '-C', '-b', '-r', '1',
         '-f', '65001', '-s', '|', '-W', '-w', '65535'],
        input=text, text=True, capture_output=True, check=False)
    output = proc.stdout + proc.stderr
    if proc.returncode:
        raise RuntimeError(output)
    return output

def file(name):
    return (ROOT / name).read_text(encoding='utf-8')

def run(name):
    return sql(file(name))

SETUP = file('scripts/s02_1_setup_sandbox.sql').replace("= N'Gxx'", "= N'G01'", 1)
CHECK = file('scripts/s02_3_self_check.sql')

def check(expected, before='', after=''):
    output = sql(before + '\nGO\n' + CHECK + '\n' + after)
    observed = {}
    for line in output.splitlines():
        cells = [cell.strip() for cell in line.split('|')]
        if len(cells) == 5 and cells[0] in {'K1', 'K2', 'K3', 'K4', 'K5'}:
            observed[cells[0]] = cells[3]
    for key, value in expected.items():
        if observed.get(key) != value:
            raise AssertionError(f'{key}: expected {value}, observed {observed}\n{output}')
    return output

def main():
    run('database/00_create_database.sql')
    run('database/01_schema_constraints.sql')
    run('database/02_seed_core.sql')
    assert '22/22' in run('database/99_verify.sql')
    assert '9/9 PASS' in run('database/04_seed_lab02_staging.sql')
    print('PASS: source verify 22/22; staging verify 9/9')

    sql(SETUP)
    check({'K1': 'PASS', 'K2': 'CHƯA LÀM', 'K3': 'CHƯA LÀM', 'K4': 'CHƯA LÀM', 'K5': 'PASS'})
    print('PASS: setup and initial K1-K5 states')

    # All starter files must execute safely while TODOs are still empty.
    for name in ['s02_partA.sql', 's02_partB1_refund.sql', 's02_partB2_import.sql']:
        sql(file('templates/' + name) + "\nGO\nIF @@TRANCOUNT <> 0 THROW 52001, 'Starter left a transaction open', 1;\n")
    check({'K1': 'PASS', 'K2': 'CHƯA LÀM', 'K3': 'CHƯA LÀM', 'K4': 'CHƯA LÀM', 'K5': 'PASS'})
    print('PASS: unfinished starters preserve source, sandbox and transaction state')

    # Setup twice must reset B1/B2 but keep answers.
    sql("USE EventPassDB_Core; UPDATE dbo.s02_Answers SET Answer=N'reset-marker' WHERE QuestionID='A1.1';")
    sql(SETUP)
    sql("""USE EventPassDB_Core;
    IF (SELECT COUNT(*) FROM dbo.s02_SourceBaseline) <> 15 THROW 52002, 'Expected 15 source snapshots', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.s02_Answers WHERE QuestionID='A1.1' AND Answer=N'reset-marker')
        THROW 52003, 'Setup erased answers', 1;
    DELETE FROM dbo.s02_Answers;
    """)
    print('PASS: repeated setup keeps A answers; resets sandbox')

    # K1 must detect edits to columns/tables the original checksum did not cover.
    for mutation in [
        "UPDATE dbo.SessionSeats SET Price=Price+1 WHERE SessionSeatID=1;",
        "UPDATE dbo.Venues SET City=N'CI test city' WHERE VenueID=1;",
        "UPDATE dbo.Tickets SET TicketCode='CI-test-code' WHERE TicketID=1;",
        "UPDATE dbo.Staging_CustomerImport SET FullName=N'CI test name' WHERE ImportRowID=1;",
    ]:
        check({'K1': 'FAIL', 'K5': 'FAIL'},
              'USE EventPassDB_Core; BEGIN TRANSACTION; ' + mutation,
              'IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;')
    check({'K1': 'PASS', 'K5': 'PASS'})
    print('PASS: source changes detected; rollback restores K1')

    # Non-status payload edits must be flagged even with no status changes.
    output = check({'K3': 'CHƯA ĐỦ'},
        'USE EventPassDB_Core; BEGIN TRANSACTION; UPDATE dbo.s02_OrderItems SET UnitPrice=UnitPrice+1 WHERE OrderItemID=1;',
        'IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;')
    assert any('B1.2|' in line and '|FAIL|' in line for line in output.splitlines())
    print('PASS: B1 detects a UnitPrice change outside the permitted status update')

    # K4 must preserve all fields of existing customers, even before importing.
    check({'K4': 'CHƯA ĐỦ'},
        "USE EventPassDB_Core; BEGIN TRANSACTION; UPDATE dbo.s02_Customers SET FullName=N'CI changed old customer' WHERE CustomerID=1;",
        'IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;')
    print('PASS: B2 detects a changed name in the original 800 customers')

    # Run the actual setup with an open transaction: it must fail at its guard.
    try:
        sql('USE EventPassDB_Core; BEGIN TRANSACTION;\nGO\n' + SETUP)
    except RuntimeError as error:
        assert '51005' in str(error), str(error)
    else:
        raise AssertionError('Setup accepted an open transaction')
    # Closing the failed sqlcmd connection rolls back the test's open transaction.
    check({'K1': 'PASS', 'K2': 'CHƯA LÀM', 'K3': 'CHƯA LÀM', 'K4': 'CHƯA LÀM', 'K5': 'PASS'})
    print('PASS: final baseline and transaction checks')

if __name__ == '__main__':
    try:
        main()
    except Exception as error:
        # Surface the exact SQL/expectation failure in the public job annotation.
        message = str(error) or type(error).__name__
        message = message.replace('%', '%25').replace('\r', '%0D').replace('\n', '%0A')
        print('::error title=SQL Server smoke check failed::' + message, flush=True)
        raise
