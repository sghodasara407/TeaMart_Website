<%@ Page Language="C#" AutoEventWireup="true" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Welcome - TeaMart</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <style>
        body, html { height: 100%; margin: 0; font-family: 'Segoe UI', sans-serif; }
        .welcome-container {
            min-height: 100vh;
            background: linear-gradient(135deg, #FF8C61 0%, #FFB085 50%, #FFA07A 100%);
            display: flex; align-items: center; justify-content: center; padding: 40px 20px;
        }
        .welcome-card {
            background-color: #241A14; color: #FFFFFF; border-radius: 24px;
            padding: 55px 45px; max-width: 720px; width: 100%; text-align: center;
            box-shadow: 0 24px 50px rgba(0, 0, 0, 0.45);
        }
        .welcome-title { font-size: 42px; font-weight: 800; margin-bottom: 18px; line-height: 1.25; }
        .welcome-desc { font-size: 18px; color: #D6CCC2; margin-bottom: 35px; line-height: 1.7; }
        .btn-enter {
            background-color: #E76F51; color: #FFF; font-size: 16px; font-weight: 700;
            border-radius: 35px; padding: 16px 52px; text-decoration: none; display: inline-block;
            transition: all 0.3s ease; box-shadow: 0 8px 20px rgba(231, 111, 81, 0.35);
        }
        .btn-enter:hover { background-color: #D45D3F; color: #FFF; transform: translateY(-3px) scale(1.03); }
        .preview-img {
            width: 140px; height: 140px; object-fit: cover; border-radius: 16px;
            border: 3px solid rgba(255, 255, 255, 0.85); box-shadow: 0 10px 24px rgba(0, 0, 0, 0.25);
            transition: transform 0.3s;
        }
        .preview-img:hover { transform: translateY(-8px); }
    </style>
</head>
<body>
    <div class="welcome-container">
        <div class="d-flex flex-column align-items-center w-100">
            <div class="welcome-card mb-5">
                <div class="welcome-title">Welcome to Our<br />Tea &amp; Coffee Store</div>
                <div class="welcome-desc">Discover handpicked fresh teas and aromatic roasted coffees crafted for true lovers.</div>
                <!-- આ બટન Home.aspx પર લઈ જશે -->
                <a href="Home.aspx" class="btn-enter">EXPLORE NOW</a>
            </div>
            <div class="d-flex gap-4 justify-content-center flex-wrap">
                <img src="https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=300" class="preview-img" alt="Tea" />
                <img src="https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=300" class="preview-img" alt="Coffee" />
                <img src="https://images.unsplash.com/photo-1576092768241-dec231879fc3?w=300" class="preview-img" alt="Green Tea" />
                <img src="https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?w=300" class="preview-img" alt="Beans" />
            </div>
        </div>
    </div>
</body>
</html>