@isTest
public class TEST_BS_RicercaProdotti {
    @isTest
    public static void testController(){
        List<Product2> noInList = new List<Product2>();
        Product2 prd = TestMethod_Data.createPrdSquadra();
        insert prd;
        noInList.add(prd);
        List<Product2> listElenco0 = BS_RicercaProdotti.getProdotti('Test', noInList, '',true);
        List<Product2> listElenco1 = BS_RicercaProdotti.getProdotti('', noInList, 'Test',false);
    }
}