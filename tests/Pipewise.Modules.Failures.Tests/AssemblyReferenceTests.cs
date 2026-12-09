namespace Pipewise.Modules.Failures.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Modules.Failures", Pipewise.Modules.Failures.AssemblyReference.Assembly.GetName().Name);
    }
}
