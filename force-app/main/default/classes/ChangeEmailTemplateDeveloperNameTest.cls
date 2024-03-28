/**
 * Created by mmarinelli on 21/09/2020.
 */
@IsTest
public class ChangeEmailTemplateDeveloperNameTest {
    @IsTest
    public static void test1(){
        EmailTemplate et = new EmailTemplate();
        et.Name='TestCambioNome';
        et.DeveloperName='TestCambioNome';
        et.FolderId=UserInfo.getUserId();
        et.TemplateType='Text';
        insert et;
        //Batch_ChangeEmailTemplateDeveloperName b = new Batch_ChangeEmailTemplateDeveloperName();
        //Database.executeBatch(b,1);
        //System.UnexpectedException: No more than one executeBatch can be called from within a test method.  Please make sure the iterable returned from your start method matches the batch size, resulting in one executeBatch invocation.
        //External entry point
        
        Datetime dt = Datetime.now().addMinutes(1);
        String CRON_EXP = '0 '+ dt.minute() + ' * ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year();
        String jobId = System.schedule('Sched_ChangeEmailTemplateDeveloperName',CRON_EXP,new Sched_ChangeEmailTemplateDeveloperName());
    }
    @IsTest
    public static void test2(){
        EmailTemplate et = new EmailTemplate();
        et.Name='Test Cambio Nome';
        et.DeveloperName='TestCambioNome_123';
        et.FolderId=UserInfo.getUserId();
        et.TemplateType='Text';
        insert et;
        //Batch_ChangeEmailTemplateDeveloperName b = new Batch_ChangeEmailTemplateDeveloperName();
        //Database.executeBatch(b,1);
        //System.UnexpectedException: No more than one executeBatch can be called from within a test method.  Please make sure the iterable returned from your start method matches the batch size, resulting in one executeBatch invocation.
        //External entry point

        Datetime dt = Datetime.now().addMinutes(1);
        String CRON_EXP = '0 '+ dt.minute() + ' * ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year();
        String jobId = System.schedule('Sched_ChangeEmailTemplateDeveloperName',CRON_EXP,new Sched_ChangeEmailTemplateDeveloperName());
    }
    @IsTest
    public static void test3(){
        EmailTemplate et = new EmailTemplate();
        et.Name='Test Cambio Nome';
        et.DeveloperName='TestCambioNome_123';
        et.FolderId=UserInfo.getUserId();
        et.TemplateType='Text';
        insert et;
        NormalizzaTemplateController.norm();

    }
}