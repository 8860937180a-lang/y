<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>委託排單系統｜Ultimate Business</title>
<link href="https://fonts.googleapis.com/css2?family=ZCOOL+KuaiLe&family=Noto+Sans+TC:wght@400;500;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
:root{
--bg1:#f3e8ff;
--bg2:#ede9fe;
--main:#d8b4fe;
--deep:#a855f7;
--accent:#f5d0fe;
--text:#4c1d95;
}
body{margin:0;font-family:'Noto Sans TC',sans-serif;background:linear-gradient(135deg,var(--bg1),var(--bg2));color:var(--text)}
header{text-align:center;padding:50px 20px 20px}
h1{font-family:'ZCOOL KuaiLe',cursive;font-size:3rem;margin:0}
.container{max-width:1200px;margin:auto;padding:20px}
.card{background:white;border-radius:25px;padding:25px;margin-bottom:30px;box-shadow:0 20px 40px rgba(139,92,246,.15)}
.section-title{font-family:'ZCOOL KuaiLe',cursive;font-size:1.6rem;margin-bottom:15px}
input,textarea{width:100%;padding:12px;border-radius:15px;border:2px solid var(--main);margin-bottom:15px}
button{background:var(--deep);border:none;padding:12px 25px;border-radius:25px;color:white;cursor:pointer}
table{width:100%;border-collapse:collapse;text-align:center}
th,td{padding:12px;border-bottom:1px solid #eee}
th{background:var(--accent)}
.badge{padding:5px 12px;border-radius:20px;font-size:.8rem;display:inline-block}
.paid{background:#bbf7d0;color:#166534}
.unpaid{background:#fecaca;color:#7f1d1d}
.progress{background:#ddd6fe;color:#4c1d95}
.hidden{display:none}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:20px}
.stat-box{background:var(--accent);padding:20px;border-radius:20px;text-align:center}
canvas{max-width:100%}
</style>
</head>
<body>
<header>
<h1>✨ 委託管理系統 ✨</h1>
<div>Ultimate 全自動商業版</div>
</header>

<div class="container">

<div class="card">
<div class="section-title">🔎 客戶查詢</div>
<input type="text" id="searchInput" placeholder="輸入名字查詢">
<button onclick="searchName()">查詢</button>
<p id="result"></p>
</div>

<div class="card">
<div class="section-title">📊 商業統計</div>
<div class="stats">
<div class="stat-box"><div>總收入</div><h2 id="totalIncome">0</h2></div>
<div class="stat-box"><div>未收款</div><h2 id="unpaidAmount">0</h2></div>
</div>
<canvas id="incomeChart"></canvas>
</div>

<div class="card">
<div class="section-title">📋 排單列表（自動讀取 Google 試算表）</div>
<table id="orderTable">
<thead>
<tr>
<th>名字</th>
<th>項目</th>
<th>交稿日</th>
<th>價格</th>
<th>付款</th>
<th>進度</th>
</tr>
</thead>
<tbody></tbody>
</table>
</div>

<div class="card">
<div class="section-title">🔐 後台管理登入</div>
<input type="password" id="adminPass" placeholder="輸入管理密碼">
<button onclick="adminLogin()">登入</button>
<p id="adminMsg"></p>
</div>

</div>

<script>
// ⚠️ 在這裡貼上你的 Google 試算表 CSV 公開連結
const sheetURL = "PASTE_YOUR_GOOGLE_SHEET_CSV_URL_HERE";

let allData = [];

async function loadSheet(){
if(sheetURL.includes("PASTE")) return;
const res = await fetch(sheetURL);
const text = await res.text();
const rows = text.split("\n").slice(1);
const tbody = document.querySelector("#orderTable tbody");
tbody.innerHTML="";
let total=0, unpaid=0;
let monthly={};
rows.forEach(r=>{
let cols=r.split(",");
if(cols.length<6) return;
let [name,item,date,price,pay,status]=cols;
price=parseInt(price);
total+=price;
if(pay.includes("未")) unpaid+=price;
let month=date.substring(0,7);
monthly[month]=(monthly[month]||0)+price;
allData.push({name,item,date,price,pay,status});
tbody.innerHTML+=`<tr>
<td>${name}</td>
<td>${item}</td>
<td>${date}</td>
<td>${price}</td>
<td><span class="badge ${pay.includes('未')?'unpaid':'paid'}">${pay}</span></td>
<td><span class="badge progress">${status}</span></td>
</tr>`;
});
document.getElementById("totalIncome").innerText="NT$"+total;
document.getElementById("unpaidAmount").innerText="NT$"+unpaid;
createChart(monthly);
}

function searchName(){
let input=document.getElementById("searchInput").value.trim();
let rows=document.querySelectorAll("#orderTable tbody tr");
let found=false;
rows.forEach(row=>{
if(row.cells[0].innerText===input){row.classList.remove("hidden");found=true}
else{row.classList.add("hidden")}
});
document.getElementById("result").innerText=found?"已顯示您的資料 💜":"查無資料";
}

function createChart(data){
new Chart(document.getElementById('incomeChart'),{
type:'bar',
data:{labels:Object.keys(data),datasets:[{label:'每月收入',data:Object.values(data)}]}
});
}

function adminLogin(){
const pass=document.getElementById("adminPass").value;
if(pass==="1234"){
document.getElementById("adminMsg").innerText="登入成功（可自行改密碼）";
}else{
document.getElementById("adminMsg").innerText="密碼錯誤";
}
}

loadSheet();
</script>

</body>
</html>
