/**
 * Created by mmarinelli on 21/09/2020.
 */

global class NormalizzaTemplateController {
    @AuraEnabled
    global static void norm(){
        Database.executeBatch(new Batch_ChangeEmailTemplateDeveloperName(),1);
    }
}