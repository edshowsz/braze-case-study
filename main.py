import pandas as pd
import subprocess
import gspread
import duckdb
import utils 
import os

from gspread_dataframe import set_with_dataframe
from dbt.cli.main import dbtRunner, dbtRunnerResult

os.environ['PYTHONUNBUFFERED'] = '1'

DATALAKE_ZIP_PATH = 'DUMMY DATALAKE.zip'

def migrate_dummy_lake_to_duckdb(datalake_zip_path: str):
    
    with duckdb.connect(database='braze.db') as conn:
    
        if not os.path.exists(datalake_zip_path):
            raise FileNotFoundError(f"{datalake_zip_path} not found in the current directory.")
        
        print(f"\n Streaming CSVs from {datalake_zip_path} into DuckDB... In average this process take 30 minutes, but can be more depending on your system performance.")
        
        # this function will extract CSVs from the ZIP and load them into duckdb
        # using chunks with a block size of 50 MB 
        utils.unzip_stream_csv_to_duckdb(
            zip_path=datalake_zip_path,
            conn=conn,
            block_size_mb=50
        )

def execute_dbt_models(cli_args:list[str]):
    print(f"\n Executing dbt models...")
    subprocess.run(
        ['dbt'] + cli_args,
        cwd='dbtz',
        check=True,
        text=True
    )
        
    
    
def get_duckdb_table(table_name: str):
    with duckdb.connect(database='braze.db') as conn:
        results = conn.execute(f"""
        select * from {table_name}
        """).fetchdf()
    return results


def send_df_to_gsheet(df: pd.DataFrame, tab_name: str, spreadsheet_id: str, service_account_path: str = 'service_account.json'):
    
    print(f"\n Sending DataFrame: {tab_name} to Google Sheets...")
    if df is None or df.empty:
        raise ValueError("DataFrame is empty")

    if not os.path.exists(service_account_path):
        raise FileNotFoundError(f"Service account file not found: {service_account_path}")

    gc = gspread.service_account(filename=service_account_path)
    sh = gc.open_by_key(spreadsheet_id)

    try:
        worksheet = sh.worksheet(tab_name)
        worksheet.clear()
        
    except gspread.exceptions.WorksheetNotFound:
        rows, cols = df.shape
        worksheet = sh.add_worksheet(title=tab_name, rows=str(rows + 5), cols=str(max(cols, 1)))

    set_with_dataframe(worksheet, df, include_index=False, include_column_header=True)

if __name__ == "__main__":
    
    migrate_dummy_lake_to_duckdb(datalake_zip_path=DATALAKE_ZIP_PATH)
    
    dbt_execution = execute_dbt_models(['run', '--profiles-dir', 'config'])
    
    output_tables = {
        'quarterly_app_group_results': get_duckdb_table('analytics.quarterly_app_group_performance'),
        'quarterly_campaigns_results': get_duckdb_table('analytics.quarterly_campaigns_performance'),
        'quarterly_canvas_results': get_duckdb_table('analytics.quarterly_canvas_performance')
    }

    
    for table_name, df in output_tables.items():
        send_df_to_gsheet(
            df=df,
            tab_name=table_name,
            spreadsheet_id='1WtGELamzTIVNtmC46bCU4wcEXv775GtnJwXeraWoO7k',
            service_account_path='gsheet_account_profile.json'
        )
