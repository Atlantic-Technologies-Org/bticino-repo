@isTest
private class Test_WS_IAM_ConfigurazionePortali {
    
    /**
     * Test method to setup data
     */
    @testSetup  
    public static void setupData(){
        Test_WS_IAM_SetupData.setup();
    }

    /**
     * Test method to run Configurazione Portali
     */
    @isTest
    public static void testConfigurazionePortali(){
        Test.startTest();

        WS_IAM_ConfigurazionePortali.Response webServiceResponse = WS_IAM_ConfigurazionePortali.ConfigurazionePortali();
        System.assert(webServiceResponse != null);

        Test.stopTest();
    }


}