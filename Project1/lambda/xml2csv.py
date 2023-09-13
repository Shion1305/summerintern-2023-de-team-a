import os
import csv
import xml.etree.ElementTree as ET

# XMLファイルの読み込み
with open("master.xml", "r") as f:
    data_source_key = f.read()

# XMLファイルを解析
root = ET.fromstring(data_source_key)
offices = root.findall("office")

# CSVファイル名
if data_source_key.find("<?") == 0:
    csv_filename = data_source_key.split("?>")[1].split("<")[1].split(">")[0] + ".csv"

# CSVファイル作成
with open(csv_filename, "w", newline="") as csvfile:
    writer = csv.writer(csvfile)
    headers = ["officeId", "officeName", "address", "phone", "managerName"]
    writer.writerow(headers)
    for office in offices:
        row_data = [
            office.find("officeId").text,
            office.find("officeName").text,
            office.find("address").text,
            office.find("phone").text,
            office.find("managerName").text,
        ]
        writer.writerow(row_data)
