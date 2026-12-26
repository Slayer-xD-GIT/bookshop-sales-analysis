"""Optional. Generate the sample CSVs with Python 3. No packages needed."""
from pathlib import Path
import csv, random, calendar
rng=random.Random(2026)
here=Path(__file__).parent
catalog=[
 ("Fiction","River Stories",400,230),("Fiction","Night Train",500,290),
 ("Academic","Calculus",900,680),("Academic","Exam Guide",800,640),
 ("Technology","Learn SQL",1000,690),("Technology","Excel Basics",700,470),
 ("Children","Animal Tales",300,150),("Children","Science Kit",500,260)]
fields="order_id order_date city category product quantity unit_price unit_cost discount_pct".split()
orders=[]
for m,n in enumerate([44,48,57,50,54,58,55,62,63,68,77,84],1):
    days=sorted(rng.choices(range(1,calendar.monthrange(2025,m)[1]+1), k=n))
    for day in days:
        city=rng.choices(["Dhaka","Chattogram","Sylhet","Khulna"],[45,25,17,13])[0]
        item=rng.choices(catalog,[17,15,14,12,10,9,13,10])[0]
        qty=rng.choice([1,1,1,2,2,3,4])
        discount=rng.choice([0,0,5,5,10,15] if m!=12 else [10,15,20,20])
        orders.append([f"BS{len(orders)+1:04}",f"2025-{m:02}-{day:02}",city,item[0],item[1],qty,item[2],item[3],discount])
raw=orders+orders[0:5]
for i,col,val in [(721,5,0),(722,2,''),(723,8,110)]:
    bad=orders[i-720].copy()
    bad[0]=f"BS{i:04}"
    bad[col]=val
    raw.append(bad)
rng.shuffle(raw)
for name,rows in [('raw_orders',raw),('clean_orders',orders)]:
    with (here/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(fields)
        w.writerows(rows)
