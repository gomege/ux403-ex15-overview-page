@AbapCatalog.sqlViewName: 'ZCDSUX403OVP00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 Overview Page'
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_OVP_00
  as select from SEPM_I_SalesOrderItem
{
  key _SalesOrder.SalesOrder,
  key SalesOrderItem,
      _Product.Product,

      @ObjectModel.foreignKey.association: '_ProductCategory'
      _Product.ProductCategory,

      @ObjectModel.foreignKey.association: '_ProductType'
      _Product.ProductType,

      _SalesOrder._Customer.CompanyName,
      @Semantics.amount.currencyCode: 'Currency'
      GrossAmountInTransacCurrency as GrossAmount,
      @Semantics.currencyCode: true
      TransactionCurrency          as Currency,
      _SalesOrder.CreationDateTime,
      'sap-icon://sales-order'     as SAPIconUrl,

      _Product._ProductType,
      _Product._ProductCategory
}
