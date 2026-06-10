"""
Customer Churn Analysis - Power BI PBIX Generation Script
Creates Power BI compatible files for .pbix creation
"""

import pandas as pd
import json
from datetime import datetime

# Load the dataset
df = pd.read_csv('/mnt/user-data/uploads/customer_churn_dataset-testing-master.csv')

print("=" * 80)
print("POWER BI PBIX GENERATION - Customer Churn Analysis")
print("=" * 80)

# ============================================================================
# 1. POWER QUERY M-LANGUAGE SCRIPT
# ============================================================================

m_query = """
// POWER QUERY SCRIPT FOR POWER BI DESKTOP
// Import customer churn data with calculated columns

let
    Source = Csv.Document(File.Contents("customer_churn_dataset.csv")),
    #"Promoted Headers" = Table.PromoteHeaders(Source),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers", {
        {"CustomerID", Int64.Type},
        {"Age", Int64.Type},
        {"Gender", type text},
        {"Tenure", Int64.Type},
        {"Usage Frequency", Int64.Type},
        {"Support Calls", Int64.Type},
        {"Payment Delay", Int64.Type},
        {"Subscription Type", type text},
        {"Contract Length", type text},
        {"Total Spend", type number},
        {"Last Interaction", Int64.Type},
        {"Churn", Int64.Type}
    }),
    #"Added Churn Status" = Table.AddColumn(
        #"Changed Type", "Churn Status",
        each if [Churn] = 1 then "Churned" else "Retained"
    ),
    #"Added Risk Score" = Table.AddColumn(
        #"Added Churn Status", "Risk Score",
        each (1 - [Tenure]/60) * 0.3 + ([Support Calls]/10) * 0.3
    )
in
    #"Added Risk Score"
"""

# ============================================================================
# 2. DAX MEASURES
# ============================================================================

dax_measures = """
// DAX MEASURES FOR POWER BI

Total Customers = COUNTA(customer_churn[CustomerID])
Churned Customers = CALCULATE([Total Customers], customer_churn[Churn] = 1)
Churn Rate = DIVIDE([Churned Customers], [Total Customers])
Average Tenure = AVERAGE(customer_churn[Tenure])
Average Total Spend = AVERAGE(customer_churn[Total Spend])
Total Revenue = SUMX(customer_churn, customer_churn[Total Spend])
Revenue at Risk = CALCULATE([Total Revenue], customer_churn[Churn] = 1)
High Risk Customers = CALCULATE([Total Customers], customer_churn[Risk Level] = "High Risk")
High Risk Churn Rate = CALCULATE([Churn Rate], customer_churn[Risk Level] = "High Risk")
"""

# Save files
with open("/mnt/user-data/outputs/PowerBI_PowerQuery.m", "w") as f:
    f.write(m_query)

with open("/mnt/user-data/outputs/PowerBI_DAX_Measures.txt", "w") as f:
    f.write(dax_measures)

print("✓ Power Query script created: PowerBI_PowerQuery.m")
print("✓ DAX measures created: PowerBI_DAX_Measures.txt")
