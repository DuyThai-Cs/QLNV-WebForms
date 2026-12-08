<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="QLNVWeb.Register" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Đăng ký tài khoản</h2>
    <asp:Label ID="lblThongBao" runat="server" EnableViewState="false"></asp:Label>
    <div class="form-row">
        <label for="<%= txtHoTen.ClientID %>">Họ tên</label>
        <asp:TextBox ID="txtHoTen" runat="server"></asp:TextBox>
    </div>
    <div class="form-row">
        <label for="<%= txtEmail.ClientID %>">Email</label>
        <asp:TextBox ID="txtEmail" runat="server"></asp:TextBox>
    </div>
    <div class="form-row">
        <label for="<%= txtMatKhau.ClientID %>">Mật khẩu</label>
        <asp:TextBox ID="txtMatKhau" runat="server" TextMode="Password"></asp:TextBox>
    </div>
    <asp:Button ID="btnDangKy" runat="server" Text="Đăng ký" OnClick="btnDangKy_Click" />
</asp:Content>
