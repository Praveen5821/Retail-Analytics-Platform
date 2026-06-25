import streamlit as st
import pandas as pd
import plotly.express as px

# Page Configuration
st.set_page_config(
    page_title="Retail Analytics Dashboard",
    page_icon="📊",
    layout="wide"
)

# Dashboard Title
st.title("📊 Retail Analytics Dashboard")

st.markdown("### Analyze sales, profit, customers and regional performance")

# Load Dataset
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
csv_path = BASE_DIR / "data" / "retail_sales_clean.csv"

print(csv_path)

df = pd.read_csv(csv_path)
df["Order Date"] = pd.to_datetime(df["Order Date"])


st.sidebar.title("📊 Retail Analytics")

st.sidebar.markdown("---")
# ==========================
# Sidebar Filters
# ==========================

st.sidebar.header("🔍 Filter Dashboard")

region = st.sidebar.multiselect(
    "Select Region",
    options=df["Region"].unique(),
    default=df["Region"].unique()
)

category = st.sidebar.multiselect(
    "Select Category",
    options=df["Category"].unique(),
    default=df["Category"].unique()
)

segment = st.sidebar.multiselect(
    "Select Segment",
    options=df["Segment"].unique(),
    default=df["Segment"].unique()
)

filtered_df = df[
    (df["Region"].isin(region)) &
    (df["Category"].isin(category)) &
    (df["Segment"].isin(segment))
]
st.sidebar.markdown("---")
st.sidebar.info("Built with Streamlit | Python | Plotly")


# ==========================
# KPI Cards
# ==========================

st.divider()

st.subheader("📈 Dashboard Overview")

col1, col2, col3, col4 = st.columns(4)

# KPI Values
total_sales = filtered_df["Sales"].sum()
total_profit = filtered_df["Profit"].sum()
total_orders = filtered_df["Order ID"].nunique()
total_customers = filtered_df["Customer ID"].nunique()

# Display KPIs
col1.metric("💰 Total Sales", f"${total_sales:,.2f}")
col2.metric("📈 Total Profit", f"${total_profit:,.2f}")
col3.metric("📦 Total Orders", total_orders)
col4.metric("👥 Total Customers", total_customers)

st.divider()


# ==========================
# Charts - Row 1
# ==========================

col1, col2 = st.columns(2)

# --------------------------
# Sales by Category
# --------------------------
with col1:

    st.subheader("📊 Sales by Category")

    category_sales = (
        filtered_df.groupby("Category")["Sales"]
        .sum()
        .reset_index()
    )

    fig = px.bar(
        category_sales,
        x="Category",
        y="Sales",
        color="Category",
        text_auto=".2s",
        title="Total Sales by Category"
    )
    fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
)

    st.plotly_chart(fig, use_container_width=True)

# --------------------------
# Sales by Region
# --------------------------
with col2:

    st.subheader("🌍 Sales by Region")

    region_sales = (
        filtered_df.groupby("Region")["Sales"]
        .sum()
        .reset_index()
    )

    fig = px.bar(
        region_sales,
        x="Region",
        y="Sales",
        color="Region",
        text_auto=".2s",
        title="Total Sales by Region"
    )
    fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
)

    st.plotly_chart(fig, use_container_width=True)


# ==========================
# Charts - Row 2
# ==========================

col3, col4 = st.columns(2)

# --------------------------
# Profit by Category
# --------------------------
with col3:

    st.subheader("💰 Profit by Category")

    profit_category = (
        filtered_df.groupby("Category")["Profit"]
        .sum()
        .reset_index()
    )

    fig = px.bar(
        profit_category,
        x="Category",
        y="Profit",
        color="Category",
        text_auto=".2s",
        title="Profit by Category"
    )
    fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
)

    st.plotly_chart(fig, use_container_width=True)

# --------------------------
# Sales by Segment
# --------------------------
with col4:

    st.subheader("🥧 Sales by Segment")

    segment_sales = (
        filtered_df.groupby("Segment")["Sales"]
        .sum()
        .reset_index()
    )

    fig = px.pie(
        segment_sales,
        names="Segment",
        values="Sales",
        hole=0.4,
        title="Sales Distribution by Segment"
    )
    fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
)

    st.plotly_chart(fig, use_container_width=True)

    st.divider()


# ==========================
# Monthly Sales Trend
# ==========================

st.subheader("📈 Monthly Sales Trend")

monthly_sales = (
    filtered_df
    .groupby(filtered_df["Order Date"].dt.to_period("M"))["Sales"]
    .sum()
    .reset_index()
)

monthly_sales["Order Date"] = monthly_sales["Order Date"].astype(str)

fig = px.line(
    monthly_sales,
    x="Order Date",
    y="Sales",
    markers=True,
    title="Monthly Sales Trend"
)
fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
)

st.plotly_chart(fig, use_container_width=True)

st.divider()


# ==========================
# Top 10 Products
# ==========================

st.subheader("🏆 Top 10 Products by Sales")

top_products = (
    filtered_df
    .groupby("Product Name")["Sales"]
    .sum()
    .sort_values(ascending=False)
    .head(10)
    .reset_index()
)

fig = px.bar(
    top_products,
    x="Sales",
    y="Product Name",
    orientation="h",
    color="Sales",
    title="Top 10 Best Selling Products"
)
fig.update_layout(
    template="plotly_white",
    title_x=0.3,
    margin=dict(l=20, r=20, t=50, b=20),
    height=450,
    legend_title_text=""
    
)

st.plotly_chart(fig, use_container_width=True)

# ==========================
# Filtered Data
# ==========================

st.subheader("📋 Filtered Dataset")

st.dataframe(filtered_df, use_container_width=True)

csv = filtered_df.to_csv(index=False).encode("utf-8")

st.download_button(
    label="📥 Download Filtered Data",
    data=csv,
    file_name="filtered_retail_data.csv",
    mime="text/csv"
)

st.subheader("💡 Business Insights")

st.markdown(f"""
- 💰 **Total Sales:** ${total_sales:,.2f}
- 📈 **Total Profit:** ${total_profit:,.2f}
- 👥 **Unique Customers:** {total_customers}
- 📦 **Total Orders:** {total_orders}
""")

st.divider()

st.markdown(
    """
    <div style='text-align:center'>
        <h4>Retail Analytics Dashboard</h4>
        <p>Developed by Praveen Prajapat</p>
    </div>
    """,
    unsafe_allow_html=True
)