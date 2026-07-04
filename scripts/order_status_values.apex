Schema.DescribeFieldResult f = Order.Status.getDescribe();
System.debug('Order.Status restricted? ' + f.isRestrictedPicklist());
for (Schema.PicklistEntry e : f.getPicklistValues()) {
    System.debug('VALUE="' + e.getValue() + '" | label="' + e.getLabel() + '" | active=' + e.isActive());
}