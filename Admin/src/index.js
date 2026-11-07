import React from "react";
import ReactDOM from "react-dom/client";
import "./index.css";
import "./styles/tokens.css";
import "./styles/adminLayout.css";
import "./styles/customTable.css";
import "./styles/adminForms.css";
import App from "./App";
import { store } from "./app/store";
import { Provider } from "react-redux";
import { ConfigProvider } from "antd";
import { gafAntdTheme } from "./theme/gafAntdTheme";

const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(
  <Provider store={store}>
    <ConfigProvider theme={gafAntdTheme}>
      <App />
    </ConfigProvider>
  </Provider>
);
