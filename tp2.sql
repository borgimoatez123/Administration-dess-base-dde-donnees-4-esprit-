con sys DBA
1/ CREATE TABLESPACE TBL01
DATAFILE 
  '/fd01tbl01.dbf' SIZE 6M,
  '/fd02tbl01.dbf' SIZE 4M
AUTOEXTEND OFF
LOGGING
EXTENT MANAGEMENT LOCAL;
2 ALTER DATABASE DEFAULT TABLESPACE TBL01;
3- CREATE TABLESPACE TBL02
DATAFILE 
  '/fd01tbl02.dbf' SIZE 10M,
  '/fd02tbl02.dbf' SIZE 10M,
  '/fd03tbl02.dbf' SIZE 5M
AUTOEXTEND OFF
LOGGING
EXTENT MANAGEMENT LOCAL;
4 ALTER TABLESPACE TBL01
ADD DATAFILE '/fd03tbl01.dbf' SIZE 20M
AUTOEXTEND OFF;
5 ALTER TABLESPACE TBL02 ONLINE;
SELECT file_name 
FROM dba_data_files 
WHERE tablespace_name = 'TBL02' 
AND file_name LIKE '%fd03tbl02.dbf';
ALTER TABLESPACE TBL02
RENAME DATAFILE '//fd03tbl02.dbf' TO '//fd03bl02.dbf';
ALTER TABLESPACE TBL02 ONLINE;
6 
SELECT tablespace_name
FROM dba_tablespaces
ORDER BY tablespace_name;
7
DECLARE
    CURSOR ts_cursor IS
        SELECT tablespace_name, COUNT(*) as file_count
        FROM dba_data_files
        GROUP BY tablespace_name
        ORDER BY tablespace_name;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Tablespace Name | Number of Datafiles');
     
    FOR ts_rec IN ts_cursor LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(ts_rec.tablespace_name, 20) || '| ' || ts_rec.file_count);
    END LOOP;
END;
/ 
8
ALTER TABLESPACE TBL01
ADD DATAFILE '/path/to/fd04tbl01.dbf' SIZE 2M
AUTOEXTEND ON NEXT 1M MAXSIZE 4M;
9 
CREATE TEMPORARY TABLESPACE MonTemp
TEMPFILE '//montemp01.dbf' SIZE 5M
AUTOEXTEND OFF
EXTENT MANAGEMENT LOCAL;

ALTER DATABASE DEFAULT TEMPORARY TABLESPACE MonTemp;
10
CREATE OR REPLACE FUNCTION FN_NBR_TAB_TEMP
RETURN NUMBER
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM dba_tablespaces
    WHERE contents = 'TEMPORARY';
    
    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20001, 'Erreur lors du comptage des tablespaces temporaires: ' || SQLERRM);
END FN_NBR_TAB_TEMP;
/
13
CREATE OR REPLACE PROCEDURE PS_DETAILS_TAB
IS
    CURSOR ts_cursor IS
        SELECT 
            t.tablespace_name,
            NVL(SUM(df.bytes) / 1024 / 1024, 0) AS total_size_mb,
            NVL(SUM(df.bytes - NVL(fs.bytes, 0)) / 1024 / 1024, 0) AS used_size_mb
        FROM dba_tablespaces t
        LEFT JOIN dba_data_files df ON t.tablespace_name = df.tablespace_name
        LEFT JOIN dba_free_space fs ON t.tablespace_name = fs.tablespace_name
        GROUP BY t.tablespace_name
        ORDER BY t.tablespace_name;
BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD('Tablespace Name', 20) || ' | ' || 
                         RPAD('Total Size (MB)', 15) || ' | ' || 
                         RPAD('Used Size (MB)', 15));
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 20, '-') || '-+-' || 
                         RPAD('-', 15, '-') || '-+-' || 
                         RPAD('-', 15, '-'));
    
    FOR ts_rec IN ts_cursor LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(ts_rec.tablespace_name, 20) || ' | ' || 
                             RPAD(ROUND(ts_rec.total_size_mb, 2), 15) || ' | ' || 
                             RPAD(ROUND(ts_rec.used_size_mb, 2), 15));
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20001, 'Erreur lors de l''affichage des détails des tablespaces : ' || SQLERRM);
END PS_DETAILS_TAB;
/



