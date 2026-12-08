using System;

namespace QLNVWeb
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            // Trang demo cho bài thực hành Git: chưa lưu vào cơ sở dữ liệu.
            lblThongBao.CssClass = "ok";
            lblThongBao.Text = Server.HtmlEncode("Đã nhận đăng ký của " + txtHoTen.Text.Trim() + " (demo, chưa lưu CSDL).");
        }
    }
}
