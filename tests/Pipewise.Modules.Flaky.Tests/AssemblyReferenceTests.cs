namespace Pipewise.Modules.Flaky.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Modules.Flaky", Pipewise.Modules.Flaky.AssemblyReference.Assembly.GetName().Name);
    }
}
