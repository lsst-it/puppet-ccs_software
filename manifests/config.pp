#
# @summary
#   Install /etc/ccs files.
#
# @api private
class ccs_software::config {
  assert_private()

  $etc_path = $ccs_software::etc_path
  ## Next two use the "unique" merge strategy in hieradata/org/lsst.yaml.
  $global_properties = $ccs_software::global_properties
  $udp_properties = $ccs_software::udp_properties

  ## Hash of templates and any arguments they take.
  $etc_files = {
    'logging.properties' => {},
    'ccsGlobal.properties' => {
      'global_properties' => $global_properties,
    },
    'udp_ccs.properties' => {
      'hostname' => $trusted['certname'],
      'udp_properties' => $udp_properties,
    },
    ## File needs to be readable by anyone who can run a CCS process,
    ## ie anyone who can login.
    'influxDb.properties' => {
      'url'      => $ccs_software::influx_url,
      'name'     => $ccs_software::influx_name,
      'username' => $ccs_software::influx_username,
      'password' => $ccs_software::influx_password,
    },
    'apc-pdu.properties' => {
      'username' => $ccs_software::apc_pdu_username,
      'password' => $ccs_software::apc_pdu_password,
    },
    'ccsDbSecrets.properties' => {
      'username' => $ccs_software::db_username,
      'password' => $ccs_software::db_password,
    },
    'ccsDbReadSecrets.properties' => {
      'username' => $ccs_software::dbread_username,
      'password' => $ccs_software::dbread_password,
      'host'     => $ccs_software::dbread_host,
      'port'     => $ccs_software::dbread_port,
      'database' => $ccs_software::dbread_database,
    },
    'ccsPayloads.properties' => {
      'host'       => $ccs_software::payload_host,
      'instrument' => $ccs_software::payload_instrument,
      'site'       => $ccs_software::payload_site,
      'slack'      => $ccs_software::payload_slack,
      'squadcast'  => $ccs_software::payload_squadcast,
    },
  }

  $attributes = {
    ensure => file,
    owner  => $ccs_software::adm_user,
    group  => $ccs_software::adm_group,
    mode   => '0664',
  }

  $etc_files.each |$file, $epp_vars| {
    if ($file == 'apc-pdu.properties') and !$ccs_software::apc_pdu {
      next()
    } elsif ($file == 'ccsDbSecrets.properties') and !$ccs_software::db_secrets {
      next()
    } elsif ($file == 'ccsDbReadSecrets.properties') and !$ccs_software::dbread_secrets {
      next()
    } elsif ($file == 'ccsPayloads.properties') and !$ccs_software::payloads {
      next()
    }
    file { "${etc_path}/${file}":
      content => epp("${module_name}/config/${file}.epp", $epp_vars),
      *       => $attributes,
    }
  }

  $ccs_software::kafka_files.each |$name, $hash| {
    $fname = $name == 'properties' ? { true => '', default => "-${name}" }
    $file = "kafka-broker${fname}.properties"
    $auth = $ccs_software::kafka_auths[$name]
    $username = $auth[0]
    $password = $auth[1]
    $epp_vars = $hash + {
      'username' => $username,
      'password' => $password,
    }
    file { "${etc_path}/${file}":
      content => epp("${module_name}/config/kafka-broker.properties.epp", $epp_vars),
      *       => $attributes,
    }
  }
}
