
from pathlib import Path
import pyarrow.csv as pa_csv
import zipfile
import duckdb

def unzip_stream_csv_to_duckdb(zip_path:str, conn:duckdb.DuckDBPyConnection, block_size_mb:int=100):
    """
    Reads massive CSV files from a ZIP directly into memory (stream) 
    in chunks, and loads them incrementally into the provided DuckDB connection.
    Uses block_size to control the size of memory chunks.
    """
    
    BLOCK_SIZE_BYTES = block_size_mb * 1024 * 1024
    zip_path = Path(zip_path)
    processed_count = 0
        
    print(f"Starting chunked processing of '{zip_path.name}' and saving to duckdb...")
    print(f"Block size set to {block_size_mb} MB ({BLOCK_SIZE_BYTES} bytes).")
    
    try:
        with zipfile.ZipFile(zip_path, 'r') as zip_ref:
            
            for member in zip_ref.namelist():
                
                if member.endswith('/') or not member.endswith('.csv'):
                    continue
                
                # It skips macOS metadata files
                if Path(member).name.startswith('._'):
                    continue
                    
                csv_filename = Path(member).name
                table_name = Path(csv_filename).stem.lower()
                
                print(f"Processing file: {csv_filename} -> Table: {table_name}")
                
                try:
                    with zip_ref.open(member) as csv_file_stream:
                        
                        read_options = pa_csv.ReadOptions(
                            use_threads=False,
                            block_size=BLOCK_SIZE_BYTES
                        )
                        
                        reader = pa_csv.open_csv(
                            csv_file_stream, 
                            read_options=read_options,
                            parse_options=pa_csv.ParseOptions(),
                            convert_options=pa_csv.ConvertOptions()
                        )
                        
                        first_chunk = True
                        chunk_rows = 0
                        
                        while True:
                            
                            try:
                                record_batch = reader.read_next_batch() 
                            
                            except StopIteration:
                                break
                            
                            except Exception as e:
                                raise e

                            if first_chunk:
                                conn.execute(f"CREATE OR REPLACE TABLE {table_name} AS SELECT * FROM record_batch")
                                first_chunk = False
                            else:
                                conn.execute(f"INSERT INTO {table_name} SELECT * FROM record_batch")
                            
                            chunk_rows += record_batch.num_rows
                            del record_batch
                        
                        processed_count += 1
                        print(f" -> Total rows loaded: {chunk_rows}")
                            
                except Exception as e:
                    print(f"ERROR processing {csv_filename}: {e}")

    except FileNotFoundError:
        print(f"ERROR: ZIP file not found at {zip_path}")
        return
    except Exception as e:
        print(f"General processing ERROR: {e}")
        return

    print(f"Processing finished. {processed_count} files converted and loaded into duckdb.")