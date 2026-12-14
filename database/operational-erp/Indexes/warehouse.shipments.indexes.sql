-- warehouse.shipments -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_shipments_order_id]
    ON [warehouse].[shipments] ([order_id]);
GO

CREATE NONCLUSTERED INDEX [IX_shipments_warehouse_id]
    ON [warehouse].[shipments] ([warehouse_id], [shipment_created_on]);
GO
