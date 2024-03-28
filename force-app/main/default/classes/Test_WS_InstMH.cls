//04/09/2014 Ramona/Alberto
@isTest(SeeAllData=true)
public class Test_WS_InstMH {

    static testMethod void Test_WS_InstMH(){

        WS_InstMH.SearchAnag();
        }
  
   
 //15/03/2018 - Ramona - Classe di test inserita qui per similarità di WS e per non crearne una nuova   
  static testMethod void Test_WS_PuntiVendita(){

        WS_PuntiVendita.SearchAnag();
        }
}