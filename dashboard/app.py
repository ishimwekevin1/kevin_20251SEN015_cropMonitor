"""CropMonitor live Oracle dashboard.

Student: ISHIMWE Kevin | 20251SEN015 | Group B
Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System

The dashboard reads the project's Oracle analytical views. It uses no mock data.
"""
from __future__ import annotations

import os
import pandas as pd
import streamlit as st
import oracledb

st.set_page_config(page_title="CropMonitor | Rwanda SAS 2024", page_icon="🌱", layout="wide")
st.title("🌱 CropMonitor")
st.caption("Rwanda Seasonal Agricultural Survey 2024 · Descriptive production and loss monitoring")

@st.cache_resource(show_spinner=False)
def get_connection():
    user = os.getenv("CROPMON_USER")
    password = os.getenv("CROPMON_PASSWORD")
    dsn = os.getenv("CROPMON_DSN")
    if not user or not password or not dsn:
        raise RuntimeError("Set CROPMON_USER, CROPMON_PASSWORD and CROPMON_DSN.")
    kwargs = {"user": user, "password": password, "dsn": dsn}
    wallet = os.getenv("TNS_ADMIN")
    if wallet:
        kwargs.update(config_dir=wallet, wallet_location=wallet)
        if os.getenv("ORACLE_WALLET_PASSWORD"):
            kwargs["wallet_password"] = os.environ["ORACLE_WALLET_PASSWORD"]
    return oracledb.connect(**kwargs)


def query_df(connection, sql, params=None):
    with connection.cursor() as cur:
        cur.execute(sql, params or {})
        names = [d[0].lower() for d in cur.description]
        rows = cur.fetchall()
    return pd.DataFrame(rows, columns=names)


def distinct_values(connection, column):
    allowed = {"agricultural_year", "season_code", "province", "district", "crop_name"}
    if column not in allowed:
        raise ValueError("Unsupported filter column")
    frame = query_df(
        connection,
        f"SELECT DISTINCT {column} FROM vw_crop_production_summary "
        f"WHERE {column} IS NOT NULL ORDER BY {column}"
    )
    return frame[column].dropna().tolist()


try:
    conn = get_connection()
    with st.sidebar:
        st.success("Oracle connection established")
        st.header("Filters")
        years = distinct_values(conn, "agricultural_year")
        seasons = distinct_values(conn, "season_code")
        provinces = distinct_values(conn, "province")
        districts = distinct_values(conn, "district")
        crops = distinct_values(conn, "crop_name")

        year = st.selectbox("Agricultural year", ["All"] + years)
        season = st.selectbox("Season", ["All"] + seasons)
        province = st.selectbox("Province", ["All"] + provinces)
        district = st.selectbox("District", ["All"] + districts)
        crop = st.selectbox("Crop", ["All"] + crops)

    filters = []
    params = {}
    for col, value in [
        ("agricultural_year", year), ("season_code", season),
        ("province", province), ("district", district), ("crop_name", crop)
    ]:
        if value != "All":
            filters.append(f"{col} = :{col}")
            params[col] = value
    where = " WHERE " + " AND ".join(filters) if filters else ""

    production = query_df(
        conn,
        """SELECT agricultural_year, season_code, province, district, crop_name,
                  farmer_crop_records, sample_harvest_kg
           FROM vw_crop_production_summary""" + where +
        " ORDER BY agricultural_year, season_code, sample_harvest_kg DESC",
        params,
    )

    st.subheader("Production overview")
    if production.empty:
        st.info("No normalized production rows are available yet. Import and map survey records into the 3NF tables first.")
    else:
        harvest = pd.to_numeric(production["sample_harvest_kg"], errors="coerce").sum()
        records = int(pd.to_numeric(production["farmer_crop_records"], errors="coerce").sum())
        k1, k2, k3 = st.columns(3)
        k1.metric("Sample harvest (kg)", f"{harvest:,.1f}")
        k2.metric("Farmer-crop records", f"{records:,}")
        k3.metric("Distinct crops", f"{production['crop_name'].nunique():,}")

        left, right = st.columns(2)
        with left:
            st.markdown("**Harvest by crop (kg)**")
            crop_chart = (production.groupby("crop_name", as_index=False)["sample_harvest_kg"]
                          .sum().sort_values("sample_harvest_kg", ascending=False).head(15))
            st.bar_chart(crop_chart.set_index("crop_name"))
        with right:
            st.markdown("**Harvest by district (kg)**")
            district_chart = (production.groupby("district", as_index=False)["sample_harvest_kg"]
                              .sum().sort_values("sample_harvest_kg", ascending=False))
            st.bar_chart(district_chart.set_index("district"))

        st.markdown("**Filtered production records**")
        st.dataframe(production, use_container_width=True, hide_index=True)

    st.divider()
    st.subheader("Reported loss by stage and cause")
    st.caption("Loss view is filtered by year, season, province and district. Crop filter does not apply because the current loss view is aggregated by loss type and geography.")
    loss_filters = []
    loss_params = {}
    for col, value in [
        ("agricultural_year", year), ("season_code", season),
        ("province", province), ("district", district)
    ]:
        if value != "All":
            loss_filters.append(f"{col} = :{col}")
            loss_params[col] = value
    loss_where = " WHERE " + " AND ".join(loss_filters) if loss_filters else ""
    losses = query_df(
        conn,
        """SELECT agricultural_year, season_code, province, district,
                  loss_stage, loss_code, loss_label, loss_observations, sample_loss_kg
           FROM vw_loss_stage_summary""" + loss_where +
        " ORDER BY sample_loss_kg DESC",
        loss_params,
    )
    if losses.empty:
        st.info("No normalized loss-cause rows are available yet. Populate LOSS_TYPE and LOSS_RECORD after questionnaire code validation.")
    else:
        loss_chart = (losses.groupby(["loss_stage", "loss_label"], as_index=False)["sample_loss_kg"]
                      .sum().sort_values("sample_loss_kg", ascending=False).head(20))
        st.bar_chart(loss_chart.set_index("loss_label"))
        st.dataframe(losses, use_container_width=True, hide_index=True)

    st.caption("Interpretation: sample totals are descriptive, not national estimates. Apply official survey weights and methodology only after verifying them with NISR documentation.")
except Exception as exc:
    st.error("The live Oracle dashboard could not load.")
    st.code(str(exc))
    st.markdown("Configure the connection environment variables and confirm that the CropMonitor views exist and are accessible.")
