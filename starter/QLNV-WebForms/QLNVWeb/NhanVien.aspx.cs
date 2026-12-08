using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QLNVWeb
{
    public partial class NhanVien : System.Web.UI.Page
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["QLNVConnection"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadData();
            }
        }

        private void LoadData()
        {
            try
            {
                using (var conn = new SqlConnection(ConnStr))
                using (var da = new SqlDataAdapter("SELECT MaNV, HoTen, PhongBan, Luong FROM NhanVien ORDER BY MaNV", conn))
                {
                    var dt = new DataTable();
                    da.Fill(dt);
                    gvNhanVien.DataSource = dt;
                    gvNhanVien.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowError("Không kết nối được CSDL QLNV. Hãy chạy file Database/QLNV.sql và kiểm tra ConnectionStrings.config. Chi tiết: " + ex.Message);
            }
        }

        protected void btnThem_Click(object sender, EventArgs e)
        {
            string hoTen = txtHoTen.Text.Trim();
            string phongBan = txtPhongBan.Text.Trim();
            decimal luong;

            if (hoTen.Length == 0 || phongBan.Length == 0 || !decimal.TryParse(txtLuong.Text.Trim(), out luong) || luong < 0)
            {
                ShowError("Vui lòng nhập đầy đủ họ tên, phòng ban và lương hợp lệ (số không âm).");
                LoadData();
                return;
            }

            try
            {
                using (var conn = new SqlConnection(ConnStr))
                using (var cmd = new SqlCommand("INSERT INTO NhanVien (HoTen, PhongBan, Luong) VALUES (@HoTen, @PhongBan, @Luong)", conn))
                {
                    cmd.Parameters.AddWithValue("@HoTen", hoTen);
                    cmd.Parameters.AddWithValue("@PhongBan", phongBan);
                    cmd.Parameters.AddWithValue("@Luong", luong);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                txtHoTen.Text = txtPhongBan.Text = txtLuong.Text = string.Empty;
                lblThongBao.CssClass = "ok";
                lblThongBao.Text = "Đã thêm nhân viên.";
            }
            catch (Exception ex)
            {
                ShowError("Không thêm được nhân viên: " + ex.Message);
            }
            LoadData();
        }

        private void ShowError(string message)
        {
            lblThongBao.CssClass = "error";
            lblThongBao.Text = Server.HtmlEncode(message);
        }
    }
}
