require 'facter'

Facter.add(:powershell_version) do
  confine kernel: 'windows'
  setcode do
    # determine powershell version
    raw_version = Facter::Core::Execution.execute('powershell -command $PSVersionTable.PSVersion.ToString()')
    version = raw_version.to_s[%r{\d+\.\d+\.\d+}]

    # validate powershell version
    if version.nil?
      Facter.warn 'Powershell version could not be determined and will be set to 0.0.0'
      next '0.0.0'
    end
    version
  rescue Facter::Core::Execution::ExecutionFailure
    Facter.warn 'Powershell version could not be determined and will be set to 0.0.0'
    '0.0.0'
  end
end
