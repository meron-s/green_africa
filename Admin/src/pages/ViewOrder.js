import React, { useEffect } from "react";
import {
  Table,
  Card,
  Row,
  Col,
  Typography,
  Tag,
  Avatar,
  Skeleton, 
  Descriptions,
} from "antd";
import { useDispatch, useSelector } from "react-redux";
import { useLocation } from "react-router-dom";
import { getaOrder } from "../features/auth/authSlice";
import {
  FaUserCircle,
  FaShoppingCart,
  FaMapMarkerAlt,
  FaDollarSign,
} from "react-icons/fa";

const { Title, Text } = Typography;

// ... (The 'columns' constant remains the same)
const columns = [
  {
    title: "Product",
    dataIndex: "product",
    key: "product",
    render: (product) => (
      <div style={{ display: "flex", alignItems: "center" }}>
        <Avatar
          shape="square"
          size={64}
          src={product.image}
          style={{ marginRight: 16 }}
        />
        <div>
          <Text strong>{product.name}</Text>
        </div>
      </div>
    ),
  },
  {
    title: "Price",
    dataIndex: "price",
    key: "price",
    render: (price) => `$${price.toFixed(2)}`,
  },
  {
    title: "Quantity",
    dataIndex: "count",
    key: "count",
  },
  {
    title: "Total",
    dataIndex: "total",
    key: "total",
    render: (total) => <Text strong>${total.toFixed(2)}</Text>,
  },
];


const ViewOrder = () => {
  const location = useLocation();
  const orderId = location.pathname.split("/")[3];
  const dispatch = useDispatch();

  useEffect(() => {
    if (orderId) {
      dispatch(getaOrder(orderId));
    }
  }, [dispatch, orderId]);

  // ✅ Get the isLoading flag from your slice as well
  const { singleOrder, isLoading } = useSelector((state) => state.auth);
  const orderState = singleOrder?.orders;
  console.log("🚀 ~ ViewOrder ~ orderState:", orderState)

  // ✅ CRUCIAL FIX: Handle the loading state
  // If isLoading is true OR orderState doesn't exist yet, show a skeleton.
  if (isLoading || !orderState) {
    return (
      <Card>
        <Skeleton active paragraph={{ rows: 10 }} />
      </Card>
    );
  }

  // --- From this point on, we can safely assume 'orderState' exists ---

  const tableData =
    orderState.cart.map((item, index) => ({
      key: index,
      product: {
        name: item.product?.title,
        image:
          item.product?.images?.[0]?.secure_url ||
          item.product?.colors?.[0]?.images?.[0]?.secure_url ||
          "",
      },
      price: item.price,
      count: item.quantity,
      total: item.price * item.quantity,
    }));

  const getStatusColor = (status) => {
    // ... (status function remains the same)
    switch (status?.toLowerCase()) {
      case "pending":
        return "orange";
      case "processing":
        return "blue";
      case "shipped":
        return "cyan";
      case "delivered":
        return "green";
      case "cancelled":
        return "red";
      default:
        return "default";
    }
  };

  

  return (
    <div>
      <Card
        bordered={false}
        title={
          <Title level={3} style={{ marginBottom: 0 }}>
            Order Details
          </Title>
        }
        extra={
          <Text type="secondary" strong>
            Order ID: #{orderState._id}
          </Text>
        }
        style={{ width: "100%" }}
      >
        <Row gutter={[24, 24]}>
          {/* ... (rest of the component JSX) ... */}
          <Col xs={24} md={8}>
            <Title level={5} style={{ display: 'flex', alignItems: 'center', gap: 8 }}><FaUserCircle /> Customer</Title>
            <Descriptions column={1} bordered size="small">
              <Descriptions.Item label="Name">{`${orderState.first_name} ${orderState.last_name}`}</Descriptions.Item>
              <Descriptions.Item label="Email">{orderState.email}</Descriptions.Item>
              <Descriptions.Item label="Phone">{orderState.phone_number}</Descriptions.Item>
            </Descriptions>
          </Col>

          <Col xs={24} md={8}>
            <Title level={5} style={{ display: 'flex', alignItems: 'center', gap: 8 }}><FaShoppingCart /> Order Info</Title>
            <Descriptions column={1} bordered size="small">
              <Descriptions.Item label="Status">
                <Tag color={getStatusColor(orderState.orderStatus)}>
                  {orderState.orderStatus?.toUpperCase()}
                </Tag>
              </Descriptions.Item>
              <Descriptions.Item label="Order Date">
                {new Date(orderState.createdAt).toLocaleDateString()}
              </Descriptions.Item>
              <Descriptions.Item label="Paid On">
                {new Date(orderState.paidAt).toLocaleDateString()}
              </Descriptions.Item>
            </Descriptions>
          </Col>

          <Col xs={24} md={8}>
            <Title level={5} style={{ display: 'flex', alignItems: 'center', gap: 8 }}><FaMapMarkerAlt /> Shipping Address</Title>
            <Text>
              {orderState.address}, <br />
              {orderState.city}, {orderState.country} <br />
              {orderState.postalCode}
            </Text>
          </Col>
        </Row>

        <Title level={4} style={{ marginTop: 32 }}>
          Items in Order
        </Title>
        <Table
          columns={columns}
          dataSource={tableData}
          pagination={false}
          style={{ marginTop: 16 }}
        />

        <Row justify="end" style={{ marginTop: 24 }}>
          <Col xs={24} sm={12} md={8}>
            <Descriptions bordered column={1} size="small" title={<div style={{ display: 'flex', alignItems: 'center', gap: 8 }}><FaDollarSign /> Totals</div>}>
              <Descriptions.Item label="Subtotal">${orderState.totalPrice.toFixed(2)}</Descriptions.Item>
              <Descriptions.Item label="Discount">
                ${(orderState.totalPrice - orderState.totalPriceAfterDiscount).toFixed(2)}
              </Descriptions.Item>
              <Descriptions.Item label={<Text strong>Grand Total</Text>}>
                <Text strong>${orderState.totalPriceAfterDiscount.toFixed(2)}</Text>
              </Descriptions.Item>
            </Descriptions>
          </Col>
        </Row>
      </Card>
    </div>
  );
};

export default ViewOrder;