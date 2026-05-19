# README: 
Sakila is a database from a DVD rental company used for testing; originally a MySQL database, it was converted to be used with **MonetDB**.

<code style ="color : red">⇒ **DISCLAIMER:** IA was used to help the conversion and even though it was manually corrected and written, it is highly recommended that you review it before using.</code>

# How-to-Use
Before moving on, make sure you have MonetDB installed.

## Install MonetDB
Install MonetDB (Windows):  
[MonetDB Windows Setup](https://www.monetdb.org/easy-setup/windows/)

Install MonetDB (Linux/Ubuntu):
```bash
wget -qO - https://www.monetdb.org/downloads/MonetDB-GPG-KEY | sudo apt-key add -
```
```bash
sudo apt update && sudo apt install -y monetdb-client monetdb5-server
```
```bash
sudo apt update
```
```bash
sudo apt install monetdb-client monetdb5-server
```
## Clone this repository
- monetdb-sakila.sql &rarr; contains both schema definitions and data
- monetdb-schema.sql &rarr; contains the database schema
- monetdb-data.sql &rarr; contains the data to be entered into the schema.

## Run it
In Linux, to start the server:
```bash
sudo monetdbd start /var/monetdb5/dbfarm
```
To create the Database:
```bash
monetdb create {database_name}
monetdb release {database_name}
```
Open the Client and Run it already with the sakila:
```bash
mclient -u monetdb -d {database_name} < MonetDB-sakila.sql
```
>if it asks for the password it's: `monetdb`

or open the Client
```bash
mclient -u monetdb -d {database_name}
```
and then:
```bash
sql> \< /your/path/to/MonetDB-sakila.sql
```
---
other info:  
Version: MonetDB Database Server Toolkit v11.53.3

---
if you find any errors, please contact me: mariwweng@gmail.com
<p style="text-align:center">
Thanks!</p>
